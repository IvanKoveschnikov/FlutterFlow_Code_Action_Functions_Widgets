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

// обеденить два списка в один. к listFile1 добавить список listFile2. Результат вывести в общий список.
Future<List<FileDTStruct>?> combiningFileDTLists(
  List<FileDTStruct>? listFile1,
  List<FileDTStruct>? listFile2,
) async {
  // Создаем новый список на основе первого списка или пустой список, если первый null
  List<FileDTStruct> combinedList =
      listFile1 != null ? List<FileDTStruct>.from(listFile1) : <FileDTStruct>[];

  // Добавляем элементы из второго списка, если он не null
  if (listFile2 != null) {
    combinedList.addAll(listFile2);
  }

  // Возвращаем объединенный список или null, если оба исходных списка были null
  return (listFile1 == null && listFile2 == null) ? null : combinedList;
}
