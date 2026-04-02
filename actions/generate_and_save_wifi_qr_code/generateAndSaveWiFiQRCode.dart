// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

/// Генерирует WiFi QR код "в фоновом режиме" (невидимо для пользователя)
/// и загружает получившийся PNG-файл напрямую в Firebase Storage.
/// Возвращает публичный downloadUrl изображения.
Future<String> generateAndSaveWiFiQRCode(
  BuildContext context,
  String? ssid,
  String? password,
  String? typeWiFi,
  String? nameFile,
  String? userFolder,
  DocumentReference? userDocRef,
) async {
  try {
    if (ssid == null || ssid.trim().isEmpty) return 'Ошибка: Укажите SSID';
    if (userDocRef == null) return 'Ошибка: Укажите userDocRef';
    if (userFolder == null || userFolder.trim().isEmpty) return 'Ошибка: Укажите userFolder';

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'Ошибка: Пользователь не авторизован';

    String escape(String value) {
      return value
          .replaceAll('\\', r'\\')
          .replaceAll(';', r'\;')
          .replaceAll(',', r'\,')
          .replaceAll(':', r'\:')
          .replaceAll('"', r'\"');
    }

    String normalizeType(String? raw) {
      final t = (raw ?? 'WPA').trim().toUpperCase();
      switch (t) {
        case 'WEP': return 'WEP';
        case 'WPA': return 'WPA';
        case 'WPA2': return 'WPA2';
        case 'WPA3': return 'WPA3';
        case 'NOPASS':
        case 'OPEN': return 'nopass';
        default: return 'WPA';
      }
    }

    final escSsid = escape(ssid);
    final escPassword = escape(password ?? '');
    final t = normalizeType(typeWiFi);

    // Формат строки конфигурации WiFi для QR кода
    final data = t == 'nopass'
        ? 'WIFI:T:nopass;S:$escSsid;;'
        : 'WIFI:T:$t;S:$escSsid;P:$escPassword;;';

    // Создаем невидимый виджет для рендера QR
    final GlobalKey repaintKey = GlobalKey();
    final overlay = Overlay.of(context);
    if (overlay == null) return 'Ошибка: Overlay недоступен';

    // Рисуем QR за пределами видимости экрана (left: -10000)
    final entry = OverlayEntry(
      builder: (_) => Positioned(
        left: -10000,
        top: -10000,
        child: RepaintBoundary(
          key: repaintKey,
          child: Container(
            width: 1000,
            height: 1000,
            color: Colors.white,
            child: PrettyQr(
              data: data,
              size: 1000,
              roundEdges: false,
              elementColor: Colors.black,
              errorCorrectLevel: QrErrorCorrectLevel.M,
            ),
          ),
        ),
      ),
    );

    overlay.insert(entry);
    await Future.delayed(const Duration(milliseconds: 200)); // Ждем рендера

    Uint8List? pngBytes;
    try {
      final RenderRepaintBoundary boundary =
          repaintKey.currentContext!.findRenderObject() as RenderRepaintBoundary;

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        entry.remove();
        return 'Ошибка: не удалось получить PNG из QR';
      }
      pngBytes = byteData.buffer.asUint8List();
    } finally {
      entry.remove(); // Удаляем невидимый виджет из памяти
    }

    // Сохранение в Firebase Storage
    final String id = const Uuid().v4();
    final String safeSsid = ssid.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    
    final String fileName = nameFile != null && nameFile.trim().isNotEmpty
        ? '${nameFile.trim()}_$id.png'
        : '${safeSsid}_${t}_$id.png';

    final String userId = userDocRef.id;
    final String safeUserFolder = userFolder.trim().replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final String filePath = 'users/$userId/$safeUserFolder/$fileName';

    final storageRef = FirebaseStorage.instance.ref().child(filePath);
    await storageRef.putData(pngBytes!);

    // Получаем и возвращаем публичную ссылку
    return await storageRef.getDownloadURL();
  } catch (e) {
    debugPrint('Ошибка: $e');
    return 'Ошибка: $e';
  }
}
