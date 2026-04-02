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

String getSizedUrl(
  String baseUrl,
  int widthPx,
) {
  /// MODIFY CODE ONLY BELOW THIS LINE

  String suffix;
  if (widthPx <= 80) {
    suffix = 's';
  } else if (widthPx <= 200) {
    suffix = 'm';
  } else if (widthPx <= 400) {
    suffix = 'l';
  } else {
    suffix = 'b';
  }

  final uri = Uri.parse(baseUrl);
  final segments = uri.pathSegments;

  // Получаем имя файла
  final filename = segments.last;
  final dot = filename.lastIndexOf('.');
  if (dot == -1) return baseUrl; // Без расширения

  final name = filename.substring(0, dot);
  final ext = filename.substring(dot);

  // Проверяем: файл уже содержит сжатый суффикс?
  final reg = RegExp(r'_([smlb])$');
  final match = reg.firstMatch(name);

  if (match == null) {
    // 👉 Если файл без суффикса (_s/_m/_l/_b) — считаем что он не был сжат → возвращаем как есть
    return baseUrl;
  }

  // Заменяем текущий суффикс на нужный
  final baseName = name.substring(0, match.start);
  final newFilename = '${baseName}_$suffix$ext';

  final newSegments = [...segments]
    ..removeLast()
    ..add(newFilename);

  return uri.replace(pathSegments: newSegments).toString();

  /// MODIFY CODE ONLY ABOVE THIS LINE
}
