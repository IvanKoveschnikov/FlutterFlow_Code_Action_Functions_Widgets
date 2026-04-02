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

import 'package:cloud_functions/cloud_functions.dart';

Future<String> callStartBotVoting(String questionId) async {
  print("Calling startBotVoting with questionId: $questionId");
  try {
    final HttpsCallable callable =
        FirebaseFunctions.instance.httpsCallable('startBotVoting');
    print("Callable created");
    final HttpsCallableResult result = await callable.call({
      'questionId': questionId,
    });
    print("Result: ${result.data}");
    return 'Success: ${result.data.toString()}';
  } catch (e) {
    print("Error: $e");
    return 'Error: $e';
  }
}
