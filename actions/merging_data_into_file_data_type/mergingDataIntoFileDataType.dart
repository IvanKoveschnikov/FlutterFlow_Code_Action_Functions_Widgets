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

Future<List<FileDTStruct>?> mergingDataIntoFileDataType(
  List<String>? listURLFileDT,
  List<FileDTStruct>? listDateFileDT,
) async {
  // Проверяем, что оба списка не null и имеют одинаковую длину.
  if (listURLFileDT == null ||
      listDateFileDT == null ||
      listURLFileDT.length != listDateFileDT.length) {
    return null; // Невозможно корректно сопоставить данные.
  }

  // Если списки пустые, но корректные (оба пустые), возвращаем пустой список.
  if (listURLFileDT.isEmpty) {
    return [];
  }

  // Создаем новый пустой список для хранения обновленных объектов.
  List<FileDTStruct> resultList = [];

  // Итерируемся по индексам списков.
  for (int i = 0; i < listDateFileDT.length; i++) {
    // Берем существующий объект.
    FileDTStruct existingFileDT = listDateFileDT[i];

    // Берем соответствующий URL.
    String url = listURLFileDT[i];

    // Создаем новый экземпляр FileDTStruct, явно копируя поля
    // и добавляя новое значение для urlFile.
    FileDTStruct newFileDT = FileDTStruct(
      nameFile: existingFileDT.nameFile,
      fileWeight: existingFileDT.fileWeight,
      typeFile: existingFileDT.typeFile,
      urlFile: url,
    );

    // Добавляем новый экземпляр в результирующий список
    resultList.add(newFileDT);
  }

  // Возвращаем готовый список.
  return resultList;
}
