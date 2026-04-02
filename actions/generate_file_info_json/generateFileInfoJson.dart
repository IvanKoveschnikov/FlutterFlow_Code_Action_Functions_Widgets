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

import 'package:path/path.dart' as path;

// Вспомогательная функция для форматирования размера файла
String _formatFileSizeForJson(int bytes) {
  if (bytes <= 0) return '0 B';
  const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
  int i = 0;
  double size = bytes.toDouble();
  while (size >= 1024 && i < suffixes.length - 1) {
    size /= 1024;
    i++;
  }
  return '${size.toStringAsFixed(i == 0 ? 0 : 1)} ${suffixes[i]}';
}

Future<dynamic> generateFileInfoJson(FFUploadedFile? inputFile) async {
  // 1. Проверяем, что файл вообще существует.
  if (inputFile == null || inputFile.bytes == null) {
    return null;
  }

  try {
    // 2. Получаем оригинальное имя из входного файла.
    // Оно будет правильным, так как первое действие его сохранило.
    final String originalName = inputFile.name ?? 'unknown.file';

    // 3. ГЕНЕРИРУЕМ УНИКАЛЬНОЕ ИМЯ для загрузки в Firebase.
    final String extension = path.extension(originalName); // ".pdf"
    final String nameWithoutExt =
        path.basenameWithoutExtension(originalName); // "имя"
    final String uniqueNameForUpload =
        '${nameWithoutExt}_${DateTime.now().millisecondsSinceEpoch}$extension';

    // 4. Вычисляем остальные метаданные.
    final int fileSize = inputFile.bytes!.length;
    final String fileFormat = extension.replaceAll('.', '').toLowerCase();

    // 5. Возвращаем JSON со всей необходимой информацией.
    return {
      'originalName': originalName, // "имя.pdf" - для показа пользователю.
      'uniqueNameForUpload':
          uniqueNameForUpload, // "имя_167...99.pdf" - для имени файла в Firebase.
      'fileSize': fileSize,
      'fileSizeFormatted': _formatFileSizeForJson(fileSize),
      'fileFormat': fileFormat.toUpperCase(),
      'success': true,
    };
  } catch (e) {
    // Обработка непредвиденных ошибок.
    return {'success': false, 'error': e.toString()};
  }
}
