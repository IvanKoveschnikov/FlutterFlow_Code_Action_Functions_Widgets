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
import '/backend/backend.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/auth/firebase_auth/auth_util.dart';

double? calculatingThePercentage(
  int? ny,
  int? nn,
  int? n,
) {
  /// MODIFY CODE ONLY BELOW THIS LINE

// Output the value using the formula n / (ny + nn)
  if (ny == null || nn == null || n == null || (ny + nn) == 0) {
    return null;
  }

  return n / (ny + nn);

  /// MODIFY CODE ONLY ABOVE THIS LINE
}
