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

String? dividethenumberCustomFunction(String? numberID) {
  /// MODIFY CODE ONLY BELOW THIS LINE

  // Split the string with a "-" sign every three characters starting from the left
  if (numberID == null || numberID.isEmpty) {
    return null;
  }

  String result = '';
  int count = 0;

  for (int i = 0; i < numberID.length; i++) {
    result += numberID[i];
    count++;

    if (count == 3 && i != numberID.length - 1) {
      result += '-';
      count = 0;
    }
  }

  return result;

  /// MODIFY CODE ONLY ABOVE THIS LINE
}
