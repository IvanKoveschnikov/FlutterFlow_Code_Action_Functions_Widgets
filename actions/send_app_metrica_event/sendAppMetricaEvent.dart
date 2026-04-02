// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:appmetrica_plugin/appmetrica_plugin.dart';

Future<void> sendAppMetricaEvent(String eventName) async {
  try {
    // Отправляем событие с переданным названием
    AppMetrica.reportEvent(eventName);

    debugPrint('AppMetrica event sent: $eventName');
  } catch (e) {
    debugPrint('AppMetrica event error: $e');
  }
}
