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

double rating(List<double>? list) {
  /// MODIFY CODE ONLY BELOW THIS LINE

  if (list == null || list.isEmpty) {
    return 0.0;
  }

  double sum = 0;
  for (double value in list) {
    sum += value;
  }
  return sum / list.length;

  /// MODIFY CODE ONLY ABOVE THIS LINE
}
