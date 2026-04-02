// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'dart:typed_data';
import 'package:uuid/uuid.dart';

class QrCodeSaverWidget extends StatefulWidget {
  const QrCodeSaverWidget({
    super.key,
    this.width,
    this.height,
    this.qrData,
    this.size = 1000.0,
    this.backgroundColor = Colors.white,
    this.dotColor = Colors.black,
    this.logoPath,
    this.logoSize = 40.0,
    this.style = LocalQrStyle.square,
    this.levelError = 'M',
    this.qrCodeId,
    this.actionSave2,
    this.colorbutton = const Color.fromARGB(30, 30, 30, 1),
    this.radiusButton = 10.0,
  });

  final double? width;
  final double? height;
  final String? qrData;
  final double size;
  final Color backgroundColor;
  final Color dotColor;
  final String? logoPath;
  final double logoSize;
  final LocalQrStyle style;
  final String levelError;
  final String? qrCodeId;
  final Future Function()? actionSave2;
  final Color colorbutton;
  final double? radiusButton;

  @override
  State<QrCodeSaverWidget> createState() => _QrCodeSaverWidgetState();
}

class _QrCodeSaverWidgetState extends State<QrCodeSaverWidget> {
  final GlobalKey _repaintBoundaryKey = GlobalKey();
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String errorMessage = '';
  bool isProcessing = false;

  int getErrorCorrectionLevel(String level) {
    switch (level) {
      case 'L':
        return QrErrorCorrectLevel.L;
      case 'M':
        return QrErrorCorrectLevel.M;
      case 'Q':
        return QrErrorCorrectLevel.Q;
      case 'H':
        return QrErrorCorrectLevel.H;
      default:
        return QrErrorCorrectLevel.M;
    }
  }

  Future<void> saveQrCodeToFirebase() async {
    if (isProcessing) return;

    setState(() {
      errorMessage = '';
      isProcessing = true;
    });

    try {
      await _saveQRCodeData();

      if (widget.actionSave2 != null) {
        await widget.actionSave2!();
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Ошибка сохранения: $e';
      });
    } finally {
      setState(() {
        isProcessing = false;
      });
    }
  }

  Future<void> _saveQRCodeData() async {
    try {
      RenderObject? renderObject =
          _repaintBoundaryKey.currentContext?.findRenderObject();

      if (renderObject is RenderRepaintBoundary) {
        final devicePixelRatio = MediaQuery.of(context).devicePixelRatio * 5;
        final ui.Image image =
            await renderObject.toImage(pixelRatio: devicePixelRatio);
        final ByteData? byteData =
            await image.toByteData(format: ui.ImageByteFormat.png);

        if (byteData == null)
          throw Exception("Ошибка преобразования изображения");

        final pngBytes = byteData.buffer.asUint8List();
        String qrCodeId = widget.qrCodeId ?? Uuid().v4();

        // Новый путь: /NRQRcode/
        String filePath = 'NRQRcode/$qrCodeId.png';

        final storageRef = _storage.ref().child(filePath);
        await storageRef.putData(pngBytes);
        String downloadUrl = await storageRef.getDownloadURL();

        String URLLink = widget.qrData ?? "";

        await _firestore.collection('qr_codes').doc(qrCodeId).set({
          'qrCodeId': qrCodeId,
          'imageUrl': downloadUrl,
          'imageQRCode': downloadUrl,
          'URLLink': URLLink,
          'createdAt': FieldValue.serverTimestamp(),
          'StorageFile': filePath,
        });

        FFAppState().update(() {
          FFAppState().listQRCodeGeneration.add(
                ParametrListQRCodeGenerationStruct(
                  imgQRCode: downloadUrl,
                  urlQRCodeStorage: filePath,
                  createdAt: DateTime.now(),
                  qrCodeId: qrCodeId,
                  linkURL: URLLink,
                ),
              );
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('QR-код успешно сохранён')),
        );
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Ошибка сохранения QR-кода: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    int errorCorrectLevel = getErrorCorrectionLevel(widget.levelError);
    final double buttonRadius = widget.radiusButton ?? 3.0;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Center(
            child: RepaintBoundary(
              key: _repaintBoundaryKey,
              child: Container(
                color: widget.backgroundColor,
                padding: const EdgeInsets.all(0.0),
                child: PrettyQr(
                  data: widget.qrData ?? "",
                  size: widget.size,
                  roundEdges: widget.style == LocalQrStyle.rounded,
                  elementColor: widget.dotColor,
                  errorCorrectLevel: errorCorrectLevel,
                  // Проверяем наличие логотипа и устанавливаем картинку только при наличии пути
                  image: widget.logoPath != null && widget.logoPath!.isNotEmpty
                      ? Image.network(widget.logoPath!).image
                      : null,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        Padding(
          padding: const EdgeInsets.only(bottom: 2.0),
          child: Container(
            width: double.infinity,
            height: 52,
            decoration: BoxDecoration(
              color: const Color.fromARGB(30, 30, 30, 1),
              borderRadius: BorderRadius.circular(buttonRadius),
            ),
            child: TextButton(
              onPressed: isProcessing ? null : saveQrCodeToFirebase,
              style: TextButton.styleFrom(
                backgroundColor: isProcessing
                    ? widget.colorbutton.withOpacity(0.7)
                    : widget.colorbutton,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(buttonRadius),
                ),
              ),
              child: isProcessing
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Генерация QR-кода...',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      'Скачать QR-код',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
            ),
          ),
        ),
        if (errorMessage.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Text(
              errorMessage,
              style: TextStyle(color: Colors.red),
            ),
          ),
      ],
    );
  }
}
