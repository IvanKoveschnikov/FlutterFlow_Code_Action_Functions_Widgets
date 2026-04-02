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

import 'dart:io';
import 'package:path_provider/path_provider.dart';

Future<void> generateCSVFile(
    // ВНИМАНИЕ: Замените 'ParametrListQRCodeGenerationStruct' на название вашего Data Type
    List<dynamic> qrCodes) async {
  
  String csv = "ID, Image URL, Storage Path, Created At\n";

  // Логика конвертации листа Struct в CSV-строку (адаптируйте под ваши поля)
  for (var qr in qrCodes) {
    csv += "${qr.qrCodeId}, ${qr.imgQRCode}, ${qr.urlQRCodeStorage}, ${qr.createdAt}\n";
  }

  // Получите путь для сохранения файла (Работает на Android/iOS)
  final directory = await getExternalStorageDirectory();
  if (directory == null) return;
  
  final path = "${directory.path}/qr_codes.csv";

  // Запишите файл
  final file = File(path);
  await file.writeAsString(csv);

  print("CSV файл сохранен по пути: $path");
}
