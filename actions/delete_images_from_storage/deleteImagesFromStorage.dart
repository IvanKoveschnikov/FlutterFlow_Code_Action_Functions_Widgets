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

/// Универсальное кастомное действие для удаления списка изображений напрямую из Firebase Storage
/// по их публичным Download-ссылкам (URL). Автоматически парсит пути.
Future<void> deleteImagesFromStorage(List<String> imgUrlList) async {
  if (imgUrlList.isEmpty) {
    return; // Если список пустой, ничего не делаем
  }

  final FirebaseStorage storage = FirebaseStorage.instance;

  for (var imgUrl in imgUrlList) {
    // ВАЖНО: Пропускаем случайные пустые строки
    if (imgUrl.isEmpty || !imgUrl.contains('firebasestorage.googleapis.com')) {
      continue;
    }

    try {
      // 1. Извлекаем путь к изображению из URL (отрезая query-параметры вроде ?alt=media...)
      final String imagePathTmp = imgUrl.split('?')[0];

      // 2. Ищем индекс "/o/" который отделяет базовый URL от Storage Path
      final int oIndex = imagePathTmp.indexOf('/o/');
      if (oIndex == -1) continue;

      // 3. Достаем сам путь (например: users%2F123%2Fphoto.jpg)
      final String imagePath = imagePathTmp.substring(oIndex + 3);

      // 4. Декодируем URL-энкодинг (%2F превращаем в / )
      final String decodedPath = Uri.decodeFull(imagePath);

      // 5. Удаляем изображение из Storage по локальному пути
      await storage.ref(decodedPath).delete();
      print('Image successfully deleted: $decodedPath');
    } catch (e) {
      print('Error deleting image: $e');
    }
  }
}
