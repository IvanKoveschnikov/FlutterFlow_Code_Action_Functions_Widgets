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

import 'dart:math';

/// Генерирует уникальный ID на основе текущего Timestamp + случайного числа
Future<String> generateTimestampId() async {
  int timestamp = DateTime.now().millisecondsSinceEpoch;
  int randomNum = Random().nextInt(9000) + 1000; // От 1000 до 9999
  
  return '$timestamp$randomNum';
}
