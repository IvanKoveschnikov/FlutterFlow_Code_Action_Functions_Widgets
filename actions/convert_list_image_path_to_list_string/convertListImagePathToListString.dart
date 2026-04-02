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

// преобразовать список из ImagePath в список string
Future<List<String>?> convertListImagePathToListString(
    List<String>? listImgPath) async {
  if (listImgPath == null || listImgPath.isEmpty) {
    return null;
  }

  try {
    List<String> stringList = [];

    for (String imagePath in listImgPath) {
      if (imagePath.isNotEmpty) {
        // Если путь уже является строкой URL или путем к файлу
        stringList.add(imagePath);
      }
    }

    return stringList.isNotEmpty ? stringList : null;
  } catch (e) {
    print('Error converting image paths to strings: $e');
    return null;
  }
}
