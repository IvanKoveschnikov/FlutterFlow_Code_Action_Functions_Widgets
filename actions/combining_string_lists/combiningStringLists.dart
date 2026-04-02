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

// обеденить два списка в один. к list1 добавить список list2. Результат вывести в общий список.
Future<List<String>?> combiningStringLists(
  List<String>? list1,
  List<String>? list2,
) async {
  // Handle null cases
  if (list1 == null && list2 == null) {
    return null;
  }

  // Create a new list to avoid modifying the original lists
  List<String> combinedList = [];

  // Add all elements from list1 if it's not null
  if (list1 != null) {
    combinedList.addAll(list1);
  }

  // Add all elements from list2 if it's not null
  if (list2 != null) {
    combinedList.addAll(list2);
  }

  return combinedList;
}
