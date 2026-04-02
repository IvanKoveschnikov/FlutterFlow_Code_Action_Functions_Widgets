import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;
import '/flutter_flow/custom_functions.dart';
import '/flutter_flow/lat_lng.dart';
import '/flutter_flow/place.dart';
import '/flutter_flow/uploaded_file.dart';
import '/backend/supabase/supabase.dart';
import '/auth/supabase_auth/auth_util.dart';

String? getCorrectFormFunction(
  int? sum,
  String? language,
  String? ruWord,
  String? enWord,
) {
  /// MODIFY CODE ONLY BELOW THIS LINE

  if (sum == null) return '';
  if (ruWord == null || enWord == null) return '';

  // Для русского языка
  if (language == 'RU' || language == 'ru') {
    int lastDigit = sum % 10;
    int lastTwoDigits = sum % 100;

    // Создаем три формы для русского слова
    String singularForm = ruWord; // например, "вопрос"
    String fewForm = '${ruWord}а'; // например, "вопроса"
    String manyForm = '${ruWord}ов'; // например, "вопросов"

    // Выбираем правильную форму по правилам русской грамматики
    if (lastTwoDigits >= 11 && lastTwoDigits <= 19) {
      return '$sum $manyForm'; // многие (11-19)
    } else if (lastDigit == 1) {
      return '$sum $singularForm'; // единственное число
    } else if (lastDigit >= 2 && lastDigit <= 4) {
      return '$sum $fewForm'; // несколько (2-4)
    } else {
      return '$sum $manyForm'; // многие (остальные случаи)
    }
  }
  // Для английского языка
  else if (language == 'EN' || language == 'en') {
    // В английском только две формы: единственное и множественное
    if (sum == 1) {
      return '$sum $enWord'; // 1 question
    } else {
      return '$sum ${enWord}s'; // 2+ questions
    }
  }
  // Если язык не определен, возвращаем просто число
  else {
    return sum.toString();
  }

  /// MODIFY CODE ONLY ABOVE THIS LINE
}
