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

String fileformat(String file) {
  /// MODIFY CODE ONLY BELOW THIS LINE

  // 1. убираем query-параметры и hash
  var cleaned = file.split('?').first.split('#').first;

  // 2. декодируем %2F и прочие escape-последовательности
  cleaned = Uri.decodeFull(cleaned);

  // 3. если строка заканчивается на '/', уберём хвост
  if (cleaned.endsWith('/')) cleaned = cleaned.substring(0, cleaned.length - 1);

  // 4. берём последний сегмент пути
  final lastSegment = cleaned.split('/').last;

  // 5. ищем точку перед расширением
  final dot = lastSegment.lastIndexOf('.');
  if (dot == -1 || dot == lastSegment.length - 1) return '';

  // 6. возвращаем расширение в нижнем регистре (png, jpg, svg …)
  return lastSegment.substring(dot + 1).toLowerCase();

  /// MODIFY CODE ONLY ABOVE THIS LINE
}
