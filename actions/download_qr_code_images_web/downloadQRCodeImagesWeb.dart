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

import 'dart:html' as html; // ТОЛЬКО ДЛЯ WEB!
import 'dart:async';

/// Пакетно загружает изображения из AppState на локальный диск пользователя в браузере.
/// ВНИМАНИЕ: Экшен использует dart:html, работает ТОЛЬКО В WEB версии.
Future downloadQRCodeImagesWeb() async {
  final qrCodeList = FFAppState().listQRCodeGeneration; // Настройте под свой AppState!

  if (qrCodeList.isEmpty) {
    print('Нет изображений для загрузки');
    return;
  }

  // Последовательно загружаем и скачиваем каждое изображение
  for (var item in qrCodeList) {
    if (item.imgQRCode != null && item.imgQRCode!.isNotEmpty) {
      try {
        final anchor = html.document.createElement('a') as html.AnchorElement
          ..href = item.imgQRCode!
          ..style.display = 'none'
          ..setAttribute('download', 'qr_code_image_${item.qrCodeId}.png');

        html.document.body?.append(anchor);
        anchor.click();
        anchor.remove();

        print('Загружено: ${item.qrCodeId}');
        await Future.delayed(const Duration(milliseconds: 500));
      } catch (e) {
        print('Ошибка скачивания: $e');
      }
    }
  }
}
