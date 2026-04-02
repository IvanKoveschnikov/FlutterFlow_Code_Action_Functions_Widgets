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

import 'package:firebase_storage/firebase_storage.dart';
import 'dart:typed_data';

/// Функция uploadFileToFirebaseExt загружает файл в Firebase Storage,
/// создавая для него уникальный путь с участием ID пользователя и
/// опционального названия папки и подпапки.
///
/// В случае успешной загрузки возвращает URL для доступа к файлу, в противном
/// случае возвращает null.
Future<String?> uploadFileToFirebaseExt(
  FFUploadedFile file,
  String userId,
  String? folderName,
  String? subFolderName,
) async {
  // Проверка входных данных
  if (userId.isEmpty) {
    throw ArgumentError('userId не может быть пустым');
  }

  if (file.bytes == null) {
    print('Ошибка: Данные файла (bytes) отсутствуют.');
    return null;
  }

  // Используем имя по умолчанию, если оно отсутствует
  final fileName =
      file.name ?? 'uploaded_file_${DateTime.now().millisecondsSinceEpoch}';

  // Построение пути
  List<String> pathSegments = ['users', userId, 'uploads'];
  if (folderName != null && folderName.isNotEmpty) {
    pathSegments.add(folderName);
  }
  if (subFolderName != null && subFolderName.isNotEmpty) {
    pathSegments.add(subFolderName);
  }
  pathSegments.add(fileName);

  final String path = pathSegments.join('/');

  try {
    // Получаем ссылку на Firebase Storage
    final storageRef = FirebaseStorage.instance.ref().child(path);

    // Загружаем файл
    final uploadTask = storageRef.putData(file.bytes!);

    // Ожидаем завершения загрузки
    await uploadTask;

    // Получаем URL для скачивания
    final downloadUrl = await storageRef.getDownloadURL();

    return downloadUrl;
  } catch (e) {
    print('Ошибка при загрузке файла: $e');
    return null;
  }
}
