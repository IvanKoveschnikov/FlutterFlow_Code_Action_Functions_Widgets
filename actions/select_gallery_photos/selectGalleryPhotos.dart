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
import 'package:file_picker/file_picker.dart';

/// Функция позволяет пользователю выбирать изображения из галереи устройства
/// и возвращает их в виде списка объектов FFUploadedFile.
///
/// В случае ошибки или отмены выбора возвращается null.
Future<List<FFUploadedFile>?> selectGalleryPhotos(bool allowMultiple) async {
  try {
    final pickedFiles = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: allowMultiple,
      withData: true,
    );

    if (pickedFiles == null || pickedFiles.files.isEmpty) {
      return null;
    }

    List<FFUploadedFile> files = [];
    for (var file in pickedFiles.files) {
      final Uint8List? fileBytes = file.bytes;
      if (fileBytes != null) {
        files.add(FFUploadedFile(
          name: file.name,
          bytes: fileBytes,
        ));
      }
    }

    return files.isNotEmpty ? files : null;
  } catch (e) {
    // If there's an error, print it to the console and return null.
    debugPrint('Error picking files: $e');
    return null;
  }
}
