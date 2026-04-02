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
import 'package:permission_handler/permission_handler.dart';
import 'package:plugin_wifi_connect/plugin_wifi_connect.dart';

Future<String> actionWIFIConnect(
  BuildContext context,
  String ssid,
  String password,
) async {
  try {
    if (ssid.isEmpty) {
      return 'Не указано имя WiFi сети';
    }

    if (Platform.isAndroid) {
      return await _connectAndroid(context, ssid, password);
    }

    if (Platform.isIOS) {
      return await _connectIOS(context, ssid, password);
    }

    return 'Неподдерживаемая платформа';
  } catch (e) {
    debugPrint('Wi-Fi Connection Error: $e');
    return 'Неизвестная ошибка: $e';
  }
}

Future<String> _ensurePermissionsAndroid(BuildContext context) async {
  try {
    final permissions = <Permission>[
      Permission.location,
      Permission.locationWhenInUse,
    ];
    final statuses = await permissions.request();

    for (final p in permissions) {
      final st = statuses[p];
      if (st == null) continue;
      if (st.isGranted) continue;
      if (st.isDenied) {
        return 'Отказано в разрешении на доступ к геолокации';
      }
      if (st.isPermanentlyDenied) {
        return 'Разрешение на геолокацию заблокировано навсегда. Откройте настройки приложения';
      }
    }
    return 'Wi-Fi сеть подключена';
  } catch (e) {
    return 'Ошибка при запросе разрешений: $e';
  }
}

Future<String> _connectAndroid(
  BuildContext context,
  String ssid,
  String password,
) async {
  try {
    final permissionResult = await _ensurePermissionsAndroid(context);
    if (permissionResult != 'Wi-Fi сеть подключена') {
      return permissionResult;
    }

    // Пытаемся подключиться к сети напрямую
    final connected =
        await PluginWifiConnect.connectToSecureNetwork(ssid, password);

    if (connected == true) {
      return 'Wi-Fi сеть подключена';
    }
    return 'Не удалось подключиться к сети "$ssid"';
  } on PlatformException catch (e) {
    final msg = e.message?.toLowerCase() ?? '';

    if (msg.contains('network not found') ||
        msg.contains('ssid not found') ||
        msg.contains('no network found')) {
      return 'Сеть "$ssid" не найдена. Проверьте правильность имени сети';
    }
    if (msg.contains('authentication') ||
        msg.contains('password') ||
        msg.contains('wrong password') ||
        msg.contains('invalid password')) {
      return 'Неверный пароль для сети "$ssid"';
    }
    if (msg.contains('permission') ||
        msg.contains('denied') ||
        msg.contains('access denied')) {
      return 'Недостаточно разрешений для подключения к WiFi';
    }
    if (msg.contains('timeout') || msg.contains('connection timeout')) {
      return 'Превышено время ожидания подключения к сети "$ssid"';
    }
    return 'Системная ошибка: ${e.message}';
  } catch (e) {
    return 'Неизвестная ошибка: $e';
  }
}

Future<String> _connectIOS(
  BuildContext context,
  String ssid,
  String password,
) async {
  try {
    // Пытаемся подключиться к сети напрямую
    final connected =
        await PluginWifiConnect.connectToSecureNetwork(ssid, password);

    if (connected == true) {
      return 'Wi-Fi сеть подключена';
    }
    return 'Не удалось подключиться к сети "$ssid"';
  } on PlatformException catch (e) {
    final msg = e.message?.toLowerCase() ?? '';

    if (msg.contains('network not found') ||
        msg.contains('ssid not found') ||
        msg.contains('no network found')) {
      return 'Сеть "$ssid" не найдена. Проверьте правильность имени сети';
    }
    if (msg.contains('authentication') ||
        msg.contains('password') ||
        msg.contains('wrong password') ||
        msg.contains('invalid password')) {
      return 'Неверный пароль для сети "$ssid"';
    }
    if (msg.contains('timeout') || msg.contains('connection timeout')) {
      return 'Превышено время ожидания подключения к сети "$ssid"';
    }
    return 'Системная ошибка: ${e.message}';
  } catch (e) {
    return 'Неизвестная ошибка: $e';
  }
}
