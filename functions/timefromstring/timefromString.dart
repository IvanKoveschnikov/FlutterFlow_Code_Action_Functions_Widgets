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

DateTime timefromString(
  String? value,
  DateTime? date,
) {
  /// MODIFY CODE ONLY BELOW THIS LINE

  if (value == null || value.trim().isEmpty || date == null) {
    return DateTime.now(); // безопасный fallback
  }

  final trimmed = value.trim();

  try {
    // Пробуем напрямую разобрать как DateTime со временем
    final parsedTime = DateFormat.jm().parseLoose(trimmed, true); // '8:30 PM'
    return DateTime(
        date.year, date.month, date.day, parsedTime.hour, parsedTime.minute);
  } catch (_) {
    // Если не формат "8:30 PM", пробуем "20:00", "14:15", "9"
    final match = RegExp(r'^(\d{1,2})(?::(\d{1,2}))?').firstMatch(trimmed);
    if (match != null) {
      final h = int.tryParse(match.group(1)!);
      final m = int.tryParse(match.group(2) ?? '0');

      if (h != null && m != null && h >= 0 && h <= 23 && m >= 0 && m <= 59) {
        return DateTime(date.year, date.month, date.day, h, m);
      }
    }
  }

  return DateTime.now(); // fallback если всё сломалось

  /// MODIFY CODE ONLY ABOVE THIS LINE
}
