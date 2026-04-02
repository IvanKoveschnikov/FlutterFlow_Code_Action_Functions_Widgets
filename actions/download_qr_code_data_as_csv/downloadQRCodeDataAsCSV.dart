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

import 'package:csv/csv.dart'; // Импорт для преобразования в CSV
import 'dart:io'; // Для работы с файлами
import 'package:path_provider/path_provider.dart'; // Для получения пути к директории
import 'package:permission_handler/permission_handler.dart'; // Для управления правами доступа
import 'dart:convert'; // Импорт для использования utf8.

Future<void> downloadQRCodeDataAsCSV() async {
  // Проверяем и запрашиваем разрешение на доступ к хранилищу
  if (await Permission.storage.request().isGranted || await Permission.manageExternalStorage.request().isGranted) {
    
    // ВНИМАНИЕ: Замените listQRCodeGeneration на название вашего списка в AppState
    final qrCodeList = FFAppState().listQRCodeGeneration;

    // Проверяем, есть ли данные для сохранения
    if (qrCodeList.isEmpty) {
      print('Нет данных для сохранения в CSV');
      return;
    }

    // Создаём заголовки для CSV
    List<List<dynamic>> rows = [
      ['QR Code ID', 'Image URL', 'URL Link', 'Created At', 'Storage File Path']
    ];

    // Генерируем строки CSV для каждого элемента списка
    for (var item in qrCodeList) {
      String createdAtString = item.createdAt != null
          ? item.createdAt!.toIso8601String()
          : ''; // Проверяем на null и форматируем

      rows.add([
        item.qrCodeId,
        item.imgQRCode,
        item.linkURL,
        createdAtString,
        item.urlQRCodeStorage
      ]);
    }

    // Преобразуем данные в CSV-формат
    final csvData = const ListToCsvConverter().convert(rows);
    // Для корректной кодировки в Excel добавляем BOM (Byte Order Mark)
    final bytes = [0xEF, 0xBB, 0xBF, ...utf8.encode(csvData)];

    // Получаем путь к директории загрузок
    Directory? directory;
    if (Platform.isAndroid) {
      // Ипользуем внешнее хранилище
      directory = await getExternalStorageDirectory();
    } else if (Platform.isIOS) {
      directory = await getApplicationDocumentsDirectory();
    }

    if (directory == null) {
      print('Не удалось получить директорию для сохранения файла');
      return;
    }

    final path = '${directory.path}/qr_code_data_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File(path);

    // Записываем данные в файл
    await file.writeAsBytes(bytes);
    print('CSV файл успешно сохранён в: $path');
  } else {
    print('Доступ к хранилищу не предоставлен пользователем');
  }
}
