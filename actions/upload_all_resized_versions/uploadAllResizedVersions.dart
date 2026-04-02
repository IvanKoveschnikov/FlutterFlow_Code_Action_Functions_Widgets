// Automatic FlutterFlow imports
import '/backend/supabase/supabase.dart';
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'dart:typed_data';
import 'package:image/image.dart' as img;
import '/flutter_flow/uploaded_file.dart';
import '/flutter_flow/upload_data.dart';

Future<String?> uploadAllResizedVersions(
  FFUploadedFile original,
  String bucket,
  String folder,
) async {
  final String originalExt = (original.name ?? 'file.png').split('.').last;
  final bool isSvg = originalExt.toLowerCase() == 'svg';
  final bool unsupported = ['heic', 'tiff', 'bmp'].contains(originalExt);

  /* ───  Единый уникальный префикс compress<timestamp>  ─── */
  final String prefix = 'compress${DateTime.now().microsecondsSinceEpoch}';

  /* ─── 1. SVG или неподдерживаемый формат  ─── */
  if (isSvg || unsupported) {
    final path = '$folder/$prefix.$originalExt';
    final urls = await uploadSupabaseStorageFiles(
      bucketName: bucket,
      selectedFiles: [
        SelectedFile(storagePath: path, bytes: original.bytes!),
      ],
    );
    return urls.isNotEmpty ? urls.first : null;
  }

  /* ─── 2. Поддерживаемые растровые  ─── */
  final img.Image? src = img.decodeImage(original.bytes!);
  if (src == null) return null;

  const sizes = {'s': 80, 'm': 200, 'l': 400, 'b': null}; // b = оригинал
  final List<SelectedFile> uploadList = [];

  for (final entry in sizes.entries) {
    final suf = entry.key;
    final width = entry.value;

    final img.Image out = (suf == 'b')
        ? src
        : img.copyResize(src,
            width: width!, interpolation: img.Interpolation.linear);
    final Uint8List bytes = Uint8List.fromList(img.encodePng(out, level: 6));
    final String name = '${prefix}_$suf.png'; // ← подчёркивание без «\»
    final String path = '$folder/$name';

    uploadList.add(SelectedFile(storagePath: path, bytes: bytes));
  }

  final urls = await uploadSupabaseStorageFiles(
    bucketName: bucket,
    selectedFiles: uploadList,
  );

  return urls
          .firstWhere(
            (u) => u.contains('_b.png'),
            orElse: () => '',
          )
          .isEmpty
      ? null
      : urls.firstWhere((u) => u.contains('_b.png'));
}
