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

import 'package:flutter/foundation.dart'; // для kIsWeb
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

FlutterLocalNotificationsPlugin? _plugin;
bool _observerAdded = false;

Future clearNotificationsOnLifecycle() async {
  if (kIsWeb) return;
  _plugin ??= FlutterLocalNotificationsPlugin();

  // Очистка уведомлений прямо при вызове (например, при открытии страницы)
  try {
    await _plugin!.cancelAll();
  } catch (e) {
    print("⚠️ Ошибка при отмене уведомлений: $e");
  }

  // Подписываемся на события жизненного цикла для автоматической очистки при возврате в приложение
  if (!_observerAdded) {
    WidgetsBinding.instance.addObserver(AppLifecycleObserver());
    _observerAdded = true;
  }
}

class AppLifecycleObserver with WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_plugin == null) return;
      try {
        _plugin!.cancelAll();
        print("✅ Уведомления очищены при возврате в приложение");
      } catch (e) {
        print("⚠️ Ошибка при отмене уведомлений: $e");
      }
    }
  }
}
