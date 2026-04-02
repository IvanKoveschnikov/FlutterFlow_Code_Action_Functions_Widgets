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
Future<List<ListIMGCardDataTypeStruct>?> combiningImageLists(
  List<ListIMGCardDataTypeStruct>? list1,
  List<ListIMGCardDataTypeStruct>? list2,
) async {
  // Handle null cases
  if (list1 == null && list2 == null) {
    return null;
  }

  if (list1 == null) {
    return List<ListIMGCardDataTypeStruct>.from(list2!);
  }

  if (list2 == null) {
    return List<ListIMGCardDataTypeStruct>.from(list1);
  }

  // Create a new list starting with list1
  List<ListIMGCardDataTypeStruct> combinedList =
      List<ListIMGCardDataTypeStruct>.from(list1);

  // Add all elements from list2 to the combined list
  combinedList.addAll(list2);

  return combinedList;
}
