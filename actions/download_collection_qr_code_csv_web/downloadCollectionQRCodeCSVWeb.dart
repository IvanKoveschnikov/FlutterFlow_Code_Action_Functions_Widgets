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

import 'package:csv/csv.dart';
import 'dart:convert';
import 'dart:html' as html; // ТОЛЬКО ДЛЯ WEB!
import 'package:cloud_firestore/cloud_firestore.dart';

/// Скачивает коллекцию qr_codes из Firestore в виде CSV файла.
/// ВНИМАНИЕ: Данный экшен работает ТОЛЬКО В WEB версии приложения, 
/// так как использует пакет dart:html. Желательно вызывать с проверкой isWeb.
Future downloadCollectionQRCodeCSVWeb() async {
  // Подключаемся к коллекции Firestore
  final CollectionReference qrCodesCollection =
      FirebaseFirestore.instance.collection('qr_codes');

  // Получаем все документы из коллекции
  final QuerySnapshot querySnapshot = await qrCodesCollection.get();
  final List<QueryDocumentSnapshot> documents = querySnapshot.docs;

  if (documents.isEmpty) {
    print('Нет данных для сохранения в CSV');
    return;
  }

  // Создаём заголовки для CSV
  List<List<dynamic>> rows = [
    [
      'QR Code ID',
      'Image URL',
      'Image QR Code',
      'QRCode Activated',
      'Belongs User',
      'URL Link',
      'Created At',
      'Storage File'
    ]
  ];

  for (var doc in documents) {
    final data = doc.data() as Map<String, dynamic>;

    String createdAtString = data['createdAt'] != null
        ? (data['createdAt'] as Timestamp).toDate().toIso8601String()
        : ''; 

    rows.add([
      data['qrCodeId'] ?? '',
      data['imageUrl'] ?? '',
      data['imageQRCode'] ?? '',
      data['QRCodeActivated'] ?? false,
      data['BelongsUser'] != null ? (data['BelongsUser'] as DocumentReference).id : '',
      data['URLLink'] ?? '',
      createdAtString,
      data['StorageFile'] ?? ''
    ]);
  }

  // Преобразуем данные в CSV-формат + указываем BOM байты для Excel
  final csvData = const ListToCsvConverter().convert(rows);
  final bytes = [0xEF, 0xBB, 0xBF, ...utf8.encode(csvData)];
  final blob = html.Blob([bytes]);

  // Создаем ссылку для скачивания файла
  final url = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.document.createElement('a') as html.AnchorElement
    ..href = url
    ..style.display = 'none'
    ..download = 'qr_code_data_${DateTime.now().toIso8601String()}.csv'; 

  html.document.body?.append(anchor);
  anchor.click();
  anchor.remove(); 
  html.Url.revokeObjectUrl(url);

  print('CSV файл успешно загружен (Web)');
}
