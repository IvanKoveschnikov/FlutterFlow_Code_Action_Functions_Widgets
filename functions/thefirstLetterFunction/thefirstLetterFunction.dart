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

/// Выводить первую букву из слова.
///
/// Буква должна быть заглавной
String? thefirstLetterFunction(String? text) {
  /// MODIFY CODE ONLY BELOW THIS LINE

  if (text != null && text.isNotEmpty) {
    return text[0].toUpperCase(); // Return the first letter in uppercase
  }
  return null; // Return null if text is null or empty
  /// MODIFY CODE ONLY ABOVE THIS LINE
}
