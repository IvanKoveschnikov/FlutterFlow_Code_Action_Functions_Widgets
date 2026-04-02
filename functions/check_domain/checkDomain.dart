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

/// Проверяет, содержится ли какой-либо из переданных доменов внутри строки url.
/// Выдает цифру (от 1 до 10) в зависимости от того, какой домен совпал первым.
int? checkDomain(
  String? url,
  String? domen1,
  String? domen2,
  String? domen3,
  String? domen4,
  String? domen5,
  String? domen6,
  String? domen7,
  String? domen8,
  String? domen9,
  String? domen10,
) {
  if (url == null || url.isEmpty) {
    return 0;
  }

  final String urlLowerCase = url.toLowerCase();

  if (domen1 != null && domen1.isNotEmpty && urlLowerCase.contains(domen1.toLowerCase())) return 1;
  if (domen2 != null && domen2.isNotEmpty && urlLowerCase.contains(domen2.toLowerCase())) return 2;
  if (domen3 != null && domen3.isNotEmpty && urlLowerCase.contains(domen3.toLowerCase())) return 3;
  if (domen4 != null && domen4.isNotEmpty && urlLowerCase.contains(domen4.toLowerCase())) return 4;
  if (domen5 != null && domen5.isNotEmpty && urlLowerCase.contains(domen5.toLowerCase())) return 5;
  if (domen6 != null && domen6.isNotEmpty && urlLowerCase.contains(domen6.toLowerCase())) return 6;
  if (domen7 != null && domen7.isNotEmpty && urlLowerCase.contains(domen7.toLowerCase())) return 7;
  if (domen8 != null && domen8.isNotEmpty && urlLowerCase.contains(domen8.toLowerCase())) return 8;
  if (domen9 != null && domen9.isNotEmpty && urlLowerCase.contains(domen9.toLowerCase())) return 9;
  if (domen10 != null && domen10.isNotEmpty && urlLowerCase.contains(domen10.toLowerCase())) return 10;

  return 0; // Совпадений не найдено
}
