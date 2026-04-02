// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/functions/index.dart'; // Imports other custom functions
import 'package:flutter/material.dart';
// Begin custom function code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

/// Возвращает сумму всех целочисленных элементов списка.
int? sumListCart(List<int>? sumList) {
  if (sumList == null || sumList.isEmpty) {
    return 0; // или null, если так нужно бизнес-логике пользователя
  }
  int totalSum = 0;
  for (int i = 0; i < sumList.length; i++) {
    totalSum += sumList[i];
  }
  return totalSum;
}
