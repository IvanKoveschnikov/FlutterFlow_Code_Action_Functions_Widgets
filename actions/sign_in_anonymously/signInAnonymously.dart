// Automatic FlutterFlow imports
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:supabase_flutter/supabase_flutter.dart';

/// Custom action: Sign in anonymously with Supabase
Future<bool> signInAnonymously() async {
  // Получаем клиент Supabase
  final supabase = Supabase.instance.client;

  try {
    // Выполняем анонимный вход
    final AuthResponse res = await supabase.auth.signInAnonymously();

    // Если сессия есть — вход успешен
    return res.session != null;
  } on AuthException catch (e) {
    // Ошибки аутентификации Supabase
    print('Auth exception: ${e.message}');
    return false;
  } catch (error) {
    // Любые другие ошибки
    print('Unexpected error: $error');
    return false;
  }
}
