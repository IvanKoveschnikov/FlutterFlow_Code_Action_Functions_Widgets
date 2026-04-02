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

String? add1tothenumberNCustomFunction(int? n) {
  /// MODIFY CODE ONLY BELOW THIS LINE

  // add +1 to the number N
  if (n != null) {
    return (n + 1).toString();
  } else {
    return null;
  }

  /// MODIFY CODE ONLY ABOVE THIS LINE
}
