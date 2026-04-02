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

Future<List<SequenceFilterTabDTStruct>?> onReorderSequenceFilterTab(
  int? oldIndex,
  int? newIndex,
  List<SequenceFilterTabDTStruct>? list,
) async {
  // Handle null cases
  if (oldIndex == null || newIndex == null || list == null) {
    return list;
  }

  // Validate indices
  if (oldIndex < 0 ||
      oldIndex >= list.length ||
      newIndex < 0 ||
      newIndex > list.length) {
    return list;
  }

  // Create a copy of the list to avoid modifying the original
  List<SequenceFilterTabDTStruct> reorderedList = List.from(list);

  // Adjust newIndex if moving element down the list
  int adjustedNewIndex = newIndex;
  if (oldIndex < newIndex) {
    adjustedNewIndex = newIndex - 1;
  }

  // Remove element from old position
  SequenceFilterTabDTStruct movedElement = reorderedList.removeAt(oldIndex);

  // Insert element at new position
  reorderedList.insert(adjustedNewIndex, movedElement);

  return reorderedList;
}
