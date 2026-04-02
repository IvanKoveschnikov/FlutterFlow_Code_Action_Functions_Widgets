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

Future<void> yandexAppMetricaAction() async {
  try {
    // Инициализация AppMetrica с вашим API ключом
    AppMetrica.activate(
        AppMetricaConfig("ad231b29-a53e-48df-ab76-aef582cd1b08"));

    // Отправляем тестовое событие для проверки работы
    AppMetrica.reportEvent('Запуск приложения (Инициализация Yandex AppMetrica)');

    debugPrint('AppMetrica initialized successfully');
  } catch (e) {
    debugPrint('AppMetrica initialization error: $e');
  }
}
