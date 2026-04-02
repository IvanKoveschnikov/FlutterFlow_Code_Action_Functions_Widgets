// Automatic FlutterFlow imports
import '/backend/supabase/supabase.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:mime_type/mime_type.dart';
import 'package:blurhash_dart/blurhash_dart.dart';
import 'package:flutter/foundation.dart' show compute, kIsWeb;

Future<List<FFUploadedFile>?> uploadPhoto(
  String? ratioStr,
  double? maxWidth,
  bool single,
  bool iosNative,
) async {
  final targetRatio = _parseRatio(ratioStr);

  /*───────────────── 1. выбор файлов ─────────────────*/
  final picks = iosNative && !kIsWeb
      ? await _pickViaImagePicker(single)
      : await _pickViaFilePicker(single);

  if (picks.isEmpty) return null;

  /*───────────────── 2. обработка ────────────────────*/
  return Future.wait(picks.map((p) async {
    final ext = p.name.split('.').last.toLowerCase();
    final stamped =
        '${DateTime.now().microsecondsSinceEpoch}.${ext.isEmpty ? 'png' : ext}';

    // — SVG оставляем без изменений
    if (ext == 'svg' || mime(stamped) == 'image/svg+xml') {
      return FFUploadedFile(name: stamped, bytes: p.bytes);
    }

    Uint8List pngBytes;
    final decoded = img.decodeImage(p.bytes);

    if (decoded != null) {
      // JPG / PNG / WEBP → isolate
      pngBytes = await compute(
        _isolateRaster,
        _IsoArgs(decoded, targetRatio, maxWidth),
      );
    } else if (!kIsWeb) {
      // HEIC / HEIF → Canvas-конвертация на нативных платформах
      pngBytes = await _codecConvert(p.bytes, targetRatio, maxWidth);
    } else {
      // Web: HEIC оставляем исходником (декодер в браузере отсутствует)
      pngBytes = p.bytes;
    }

    final img.Image dims =
        img.decodeImage(pngBytes) ?? img.Image(width: 1, height: 1);
    final blur = await compute(_blurHash, pngBytes);

    return FFUploadedFile(
      name: stamped.replaceAll(RegExp(r'\.\w+$'), '.png'),
      bytes: pngBytes,
      width: dims.width.toDouble(),
      height: dims.height.toDouble(),
      blurHash: blur,
    );
  }));
}

/*───────── helpers ─────────*/

class _Picked {
  _Picked(this.name, this.bytes);
  final String name;
  final Uint8List bytes;
}

/* iOS-native: Фото / Камера Roll */
Future<List<_Picked>> _pickViaImagePicker(bool single) async {
  final picker = ImagePicker();
  if (single) {
    final XFile? x = await picker.pickImage(source: ImageSource.gallery);
    if (x == null) return [];
    return [_Picked(x.name, await x.readAsBytes())];
  }
  final xs = await picker.pickMultiImage();
  return [for (final x in xs) _Picked(x.name, await x.readAsBytes())];
}

/* Android / Desktop / Web: file_picker */
Future<List<_Picked>> _pickViaFilePicker(bool single) async {
  final res = await FilePicker.platform.pickFiles(
    allowMultiple: !single,
    withData: true,
    type: FileType.custom,
    allowedExtensions: [
      'png',
      'jpg',
      'jpeg',
      'gif',
      'webp',
      'bmp',
      'tif',
      'tiff',
      'heic',
      'heif',
      'svg',
    ],
  );
  return res == null
      ? []
      : res.files.map((f) => _Picked(f.name, f.bytes!)).toList();
}

/* isolate — crop, resize, PNG */
class _IsoArgs {
  const _IsoArgs(this.image, this.ratio, this.maxW);
  final img.Image image;
  final double ratio;
  final double? maxW;
}

Uint8List _isolateRaster(_IsoArgs a) {
  var i = a.image;
  final cur = i.width / i.height;

  if ((cur - a.ratio).abs() > .01) {
    if (cur > a.ratio) {
      final w = (i.height * a.ratio).round();
      i = img.copyCrop(i,
          x: ((i.width - w) ~/ 2), y: 0, width: w, height: i.height);
    } else {
      final h = (i.width / a.ratio).round();
      i = img.copyCrop(i,
          x: 0, y: ((i.height - h) ~/ 2), width: i.width, height: h);
    }
  }
  if (a.maxW != null && a.maxW! < i.width) {
    final k = a.maxW! / i.width;
    i = img.copyResize(i,
        width: a.maxW!.round(), height: (i.height * k).round());
  }
  return Uint8List.fromList(img.encodePng(i));
}

/* HEIC/HEIF → PNG (iOS/Android) */
Future<Uint8List> _codecConvert(
    Uint8List src, double ratio, double? maxW) async {
  final codec = await ui.instantiateImageCodec(src);
  final frame = await codec.getNextFrame();
  final raw = frame.image;

  int cw = raw.width, ch = raw.height, cx = 0, cy = 0;
  final cur = cw / ch;
  if ((cur - ratio).abs() > .01) {
    if (cur > ratio) {
      cw = (ch * ratio).round();
      cx = ((raw.width - cw) ~/ 2);
    } else {
      ch = (cw / ratio).round();
      cy = ((raw.height - ch) ~/ 2);
    }
  }
  int ow = cw, oh = ch;
  if (maxW != null && maxW < cw) {
    final k = maxW / cw;
    ow = maxW.round();
    oh = (ch * k).round();
  }

  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawImageRect(
    raw,
    ui.Rect.fromLTWH(
        cx.toDouble(), cy.toDouble(), cw.toDouble(), ch.toDouble()),
    ui.Rect.fromLTWH(0, 0, ow.toDouble(), oh.toDouble()),
    ui.Paint(),
  );
  final out = await recorder.endRecording().toImage(ow, oh);
  return (await out.toByteData(format: ui.ImageByteFormat.png))!
      .buffer
      .asUint8List();
}

/* BlurHash */
String _blurHash(Uint8List bytes) {
  final img.Image? s = img.decodeImage(bytes);
  if (s == null) return '';
  return BlurHash.encode(img.copyResize(s, width: 64)).hash;
}

/* ratio parser */
double _parseRatio(String? s) {
  if (s == null || s.trim().isEmpty) return 1.0;
  final p = s.replaceAll('/', ':').split(':');
  if (p.length != 2) return 1.0;
  final w = double.tryParse(p[0]) ?? 1.0;
  final h = double.tryParse(p[1]) ?? 1.0;
  return w / h;
}
