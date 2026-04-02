// Automatic FlutterFlow imports
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';

import 'package:flutter/services.dart'; // Добавляем импорт для SystemChrome

/// Действие для принудительной блокировки ориентации экрана.
/// Оставляет доступным только вертикальный (портретный) режим работы приложения.
Future blockOrientationAction() async {
  // Блокируем ориентацию при помощи системного вызова Flutter.
  // DeviceOrientation.portraitUp означает стандартное расположение (динамик сверху).
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
}
