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

/// Функция для правильного склонения слов на основе количественного числительного.
/// Поддерживает логику падежей русского языка и множественное число английского языка.
String? getCorrectFormFunction(
  int? sum,
  String? language,
  String? ruWord,
  String? enWord,
) {
  if (sum == null) return '';
  if (ruWord == null || enWord == null) return '';

  // Для русского языка (RU)
  if (language == 'RU') {
    int lastDigit = sum % 10;
    int lastTwoDigits = sum % 100;

    // Создаем три формы для русского слова
    // Пример: ruWord = "вопрос"
    String singularForm = ruWord; // например, "вопрос" (Именительный)
    String fewForm = '${ruWord}а'; // например, "вопроса" (Родительный: 2,3,4)
    String manyForm = '${ruWord}ов'; // например, "вопросов" (Родительный мн.ч: 5+)

    if (lastTwoDigits >= 11 && lastTwoDigits <= 19) {
      return '$sum $manyForm'; // от 11 до 19
    } else if (lastDigit == 1) {
      return '$sum $singularForm'; // 1, 21, 31...
    } else if (lastDigit >= 2 && lastDigit <= 4) {
      return '$sum $fewForm'; // 2,3,4, 22,23,24...
    } else {
      return '$sum $manyForm'; // 0, 5-9
    }
  }
  // Для английского языка (EN)
  else if (language == 'EN') {
    if (sum == 1) {
      return '$sum $enWord'; // 1 question
    } else {
      return '$sum ${enWord}s'; // 2+ questions
    }
  }
  // Fallback
  else {
    return sum.toString();
  }
}
