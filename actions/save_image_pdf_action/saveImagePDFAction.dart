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
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image/image.dart' as img;
import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:file_saver/file_saver.dart';

/// Сохраняет изображение по публичной URL-ссылке в формате PDF на устройство устройства пользователя.
/// Использует пакет file_saver для обеспечения работы на iOS, Android и Web.
Future<String?> saveImagePDFAction(
  String? url,
  String? customPath,
  String? name,
) async {
  if (url == null || url.isEmpty) {
    print('Error: URL is null or empty');
    return null;
  }

  try {
    if (!kIsWeb) {
      Map<Permission, PermissionStatus> statuses = await [
        Permission.storage,
        Permission.photos,
      ].request();

      if (statuses[Permission.storage] != PermissionStatus.granted &&
          (Platform.isIOS && statuses[Permission.photos] != PermissionStatus.granted)) {
        print('Storage permission denied');
        return null;
      }
    }

    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) {
      print('Failed to download image: ${response.statusCode}');
      return null;
    }

    final imageBytes = response.bodyBytes;

    final decodedImage = await compute(_decodeImage, imageBytes);
    if (decodedImage == null) return null;

    final optimizedImage = await compute(_optimizeImage, decodedImage);
    final optimizedBytes = await compute(_encodeToPng, optimizedImage);

    final pdfBytes = await _createPdf(optimizedBytes, optimizedImage.width, optimizedImage.height);

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final filename = (name != null && name.isNotEmpty)
        ? _sanitizeFileName(name.replaceAll('.pdf', ''))
        : 'image_$timestamp';

    if (kIsWeb || Platform.isIOS || Platform.isAndroid) {
      await FileSaver.instance.saveAs(
        name: filename,
        bytes: pdfBytes,
        ext: 'pdf',
        mimeType: MimeType.pdf,
      );
      return 'saved_via_file_saver';
    } else {
      String saveDirectory = customPath?.isNotEmpty == true
          ? customPath!
          : (await getTemporaryDirectory()).path;

      if (!Directory(saveDirectory).existsSync()) {
        await Directory(saveDirectory).create(recursive: true);
      }

      final filePath = '$saveDirectory/$filename.pdf';
      await File(filePath).writeAsBytes(pdfBytes);
      return filePath;
    }
  } catch (e) {
    print('Error in saveImagePDFAction: $e');
    return null;
  }
}

img.Image? _decodeImage(Uint8List imageBytes) => img.decodeImage(imageBytes);

img.Image _optimizeImage(img.Image image) {
  int maxDimension = 2000;
  if (image.width > maxDimension || image.height > maxDimension) {
    double ratio = image.width > image.height
        ? maxDimension / image.width
        : maxDimension / image.height;
    return img.copyResize(
      image,
      width: (image.width * ratio).round(),
      height: (image.height * ratio).round(),
      interpolation: img.Interpolation.average,
    );
  }
  return image;
}

Uint8List _encodeToPng(img.Image image) => Uint8List.fromList(img.encodePng(image));

Future<Uint8List> _createPdf(Uint8List imageBytes, int width, int height) async {
  final pdf = pw.Document();
  final isLandscape = width > height;

  pdf.addPage(
    pw.Page(
      orientation: isLandscape ? pw.PageOrientation.landscape : pw.PageOrientation.portrait,
      build: (pw.Context context) {
        return pw.Center(
          child: pw.Image(
            pw.MemoryImage(imageBytes),
            fit: pw.BoxFit.contain,
          ),
        );
      },
    ),
  );
  return await pdf.save();
}

String _sanitizeFileName(String fileName) {
  return fileName.replaceAll(RegExp(r'[\/\\:\*\?"<>\|\s]'), '_');
}
