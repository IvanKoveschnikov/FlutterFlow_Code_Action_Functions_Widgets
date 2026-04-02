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

double? calculatingThePercentage100(
  int ny,
  int nn,
  int n,
) {
  /// MODIFY CODE ONLY BELOW THIS LINE

  // Проверяем, чтобы сумма ny + nn не была 0
  if ((ny + nn) == 0) {
    return 0;
  }

  // Вычисляем процент
  double percentage = (n / (ny + nn)) * 100;

  // Округляем до 2 знаков после запятой
  return double.parse(percentage.toStringAsFixed(2));

  /// MODIFY CODE ONLY ABOVE THIS LINE
}
