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

String? outputNcharactersCustomFunction(
  String? text,
  int? n,
) {
  /// MODIFY CODE ONLY BELOW THIS LINE

  // output N characters, the last three characters are "..."
  if (text == null || n == null) {
    return null;
  }

  if (text.length <= n) {
    return text;
  }

  return text.substring(0, n - 3) + '...';

  /// MODIFY CODE ONLY ABOVE THIS LINE
}
