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

DateTime? endTimerQuestion(
  DateTime? currentTime,
  int? timer,
) {
  /// MODIFY CODE ONLY BELOW THIS LINE

  // Write a function that will add the specified number of minutes to the "currentTime" - DateTime parameter via the "Timer" - integer parameter. And output the resulting time
  if (currentTime == null || timer == null) {
    return null;
  }

  DateTime endTime = currentTime.add(Duration(minutes: timer));
  return endTime;

  /// MODIFY CODE ONLY ABOVE THIS LINE
}
