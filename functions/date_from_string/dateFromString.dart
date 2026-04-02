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

DateTime dateFromString(
  String? value,
  DateTime? time,
) {
  /// MODIFY CODE ONLY BELOW THIS LINE

  final baseTime = time ?? DateTime.now();
  final trimmed = value?.trim() ?? '';

  final formats = [
    DateFormat('yyyy-MM-dd'),
    DateFormat('dd.MM.yyyy'),
    DateFormat('dd/MM/yyyy'),
    DateFormat('MM/dd/yyyy'),
    DateFormat('dd MMMM yyyy', 'ru'),
    DateFormat('MMMM d, yyyy', 'en_US'),
  ];

  // Попробуем ddMMyyyy вручную
  if (RegExp(r'^\d{8}$').hasMatch(trimmed)) {
    try {
      final day = int.parse(trimmed.substring(0, 2));
      final month = int.parse(trimmed.substring(2, 4));
      final year = int.parse(trimmed.substring(4, 8));
      return DateTime(year, month, day, baseTime.hour, baseTime.minute);
    } catch (_) {}
  }

  for (final format in formats) {
    try {
      final parsed = format.parseStrict(trimmed);
      return DateTime(parsed.year, parsed.month, parsed.day, baseTime.hour,
          baseTime.minute);
    } catch (_) {
      continue;
    }
  }

  try {
    final parsed = DateTime.tryParse(trimmed);
    if (parsed != null) {
      return DateTime(parsed.year, parsed.month, parsed.day, baseTime.hour,
          baseTime.minute);
    }
  } catch (_) {}

  return DateTime(
    baseTime.year,
    baseTime.month,
    baseTime.day,
    baseTime.hour,
    baseTime.minute,
  );

  /// MODIFY CODE ONLY ABOVE THIS LINE
}
