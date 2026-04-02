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

import 'package:firebase_storage/firebase_storage.dart';
import 'dart:typed_data';

Future<List<String>?> uploadMultipleFilesToFirebase(
  List<FFUploadedFile> files,
  String userId,
  String? folderName,
  String? subFolderName,
) async {
  if (files.isEmpty || userId.isEmpty) {
    return null;
  }

  List<String> downloadUrls = [];
  String basePath = 'users/$userId/uploads';

  try {
    for (var file in files) {
      if (file.bytes == null) {
        continue;
      }

      final fileName =
          file.name ?? 'uploaded_file_${DateTime.now().millisecondsSinceEpoch}';

      List<String> pathSegments = [basePath];
      if (folderName != null && folderName.isNotEmpty) {
        pathSegments.add(folderName);
      }
      if (subFolderName != null && subFolderName.isNotEmpty) {
        pathSegments.add(subFolderName);
      }
      pathSegments.add(fileName);

      final String path = pathSegments.join('/');

      final storageRef = FirebaseStorage.instance.ref().child(path);

      await storageRef.putData(file.bytes!);

      final downloadUrl = await storageRef.getDownloadURL();
      downloadUrls.add(downloadUrl);
    }

    return downloadUrls.isNotEmpty ? downloadUrls : null;
  } catch (e) {
    print('Error uploading multiple files: $e');
    return null;
  }
}
