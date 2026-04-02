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
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image/image.dart' as img;
import 'package:flutter/foundation.dart';
import 'package:file_saver/file_saver.dart';

/// Сохраняет изображение по URL, предварительно обернув его в Base64 внутрь SVG файла.
Future<String?> saveImageSVGAction(
  String? url,
  String? customPath,
  String? name,
) async {
  if (url == null || url.isEmpty) return null;

  try {
    if (!kIsWeb) {
      Map<Permission, PermissionStatus> statuses = await [
        Permission.storage,
        Permission.photos,
      ].request();

      if (statuses[Permission.storage] != PermissionStatus.granted &&
          (Platform.isIOS && statuses[Permission.photos] != PermissionStatus.granted)) {
        return null;
      }
    }

    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) return null;

    final imageBytes = response.bodyBytes;
    final decodedImage = await compute(_decodeImage, imageBytes);
    if (decodedImage == null) return null;

    final optimizedImage = await compute(_optimizeImage, decodedImage);
    final optimizedBytes = await compute(_encodeImage, optimizedImage);

    final base64Image = base64Encode(optimizedBytes);

    String mimeType = "image/jpeg";
    if (url.toLowerCase().endsWith('.png')) mimeType = "image/png";
    if (url.toLowerCase().endsWith('.gif')) mimeType = "image/gif";

    final svgContent = _createSvgWithImage(base64Image, mimeType, optimizedImage.width, optimizedImage.height);
    final svgBytes = utf8.encode(svgContent);

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final filename = (name != null && name.isNotEmpty)
        ? _sanitizeFileName(name.replaceAll('.svg', ''))
        : 'image_$timestamp';

    if (kIsWeb || Platform.isIOS || Platform.isAndroid) {
      await FileSaver.instance.saveAs(
        name: filename,
        bytes: Uint8List.fromList(svgBytes),
        ext: 'svg',
        mimeType: MimeType.other,
      );
      return 'saved_via_file_saver';
    } else {
      String saveDirectory = customPath?.isNotEmpty == true
          ? customPath!
          : (await getTemporaryDirectory()).path;

      if (!Directory(saveDirectory).existsSync()) await Directory(saveDirectory).create(recursive: true);

      final filePath = '$saveDirectory/$filename.svg';
      await File(filePath).writeAsBytes(svgBytes);
      return filePath;
    }
  } catch (e) {
    print('Error: $e');
    return null;
  }
}

img.Image? _decodeImage(Uint8List imageBytes) => img.decodeImage(imageBytes);

img.Image _optimizeImage(img.Image image) {
  int maxDimension = 1200;
  if (image.width > maxDimension || image.height > maxDimension) {
    double ratio = image.width > image.height
        ? maxDimension / image.width
        : maxDimension / image.height;
    return img.copyResize(image,
        width: (image.width * ratio).round(), height: (image.height * ratio).round(), interpolation: img.Interpolation.average);
  }
  return image;
}

bool _hasTransparency(img.Image image) {
  for (int y = 0; y < image.height; y++) {
    for (int x = 0; x < image.width; x++) {
      if (image.getPixel(x, y).a < 255) return true;
    }
  }
  return false;
}

Uint8List _encodeImage(img.Image image) {
  if (_hasTransparency(image)) {
    return Uint8List.fromList(img.encodePng(image, level: 6));
  } else {
    return Uint8List.fromList(img.encodeJpg(image, quality: 90));
  }
}

String _createSvgWithImage(String base64Image, String mimeType, int width, int height) {
  return '''<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<svg xmlns="http://www.w3.org/2000/svg" width="$width" height="$height" viewBox="0 0 $width $height">
  <image href="data:$mimeType;base64,$base64Image" width="$width" height="$height" />
</svg>''';
}

String _sanitizeFileName(String fileName) => fileName.replaceAll(RegExp(r'[\/\\:\*\?"<>\|\s]'), '_');
