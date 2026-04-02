// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'dart:math';

/// Custom action: Generate Unique 9-digit User ID
Future<int> iDUsersCustomAction() async {
  // Create a unique 9-digit digital ID for the user and pass the result to the ID Users variable.
  // The unique ID must not be repeated and must not start from zero (0)

  List<int> usedIDs = [];
  int id = 100000000 + Random().nextInt(900000000); // Generate a random 9-digit number

  while (usedIDs.contains(id) || id.toString().startsWith('0')) {
    id = 100000000 + Random().nextInt(900000000); 
  }

  usedIDs.add(id); // Add the generated ID to the list of used IDs

  return id;
}
