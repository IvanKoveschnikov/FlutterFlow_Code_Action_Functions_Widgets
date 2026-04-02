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

import 'dart:io';
import 'package:flutter/services.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

Future<bool> checkingWiFi() async {
  try {
    if (Platform.isAndroid) {
      return await _checkWiFiAndroid();
    }

    if (Platform.isIOS) {
      return await _checkWiFiIOS();
    }

    // Для других платформ возвращаем false
    return false;
  } catch (e) {
    debugPrint('WiFi Check Error: $e');
    return false;
  }
}

Future<bool> _checkWiFiAndroid() async {
  try {
    // Проверяем состояние подключения
    final connectivityResult = await Connectivity().checkConnectivity();

    // Если есть WiFi подключение (даже без интернета) - модуль включен
    if (connectivityResult == ConnectivityResult.wifi) {
      return true;
    }

    // Если нет WiFi подключения - модуль выключен
    return false;
  } on PlatformException catch (e) {
    debugPrint('Android WiFi Check Error: ${e.message}');
    return false;
  } catch (e) {
    debugPrint('Android WiFi Check Unknown Error: $e');
    return false;
  }
}

Future<bool> _checkWiFiIOS() async {
  try {
    // Проверяем состояние подключения
    final connectivityResult = await Connectivity().checkConnectivity();

    // Если есть WiFi подключение (даже без интернета) - модуль включен
    if (connectivityResult == ConnectivityResult.wifi) {
      return true;
    }

    // Если нет WiFi подключения - модуль выключен
    return false;
  } on PlatformException catch (e) {
    debugPrint('iOS WiFi Check Error: ${e.message}');
    return false;
  } catch (e) {
    debugPrint('iOS WiFi Check Unknown Error: $e');
    return false;
  }
}
