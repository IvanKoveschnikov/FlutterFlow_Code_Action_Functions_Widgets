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

import 'index.dart'; // Imports other custom actions

import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:async';

Future<String> qrScannerAction(
  BuildContext context,
  Color lineColor,
  String cancelButtonText,
  bool showFlashIcon,
) async {
  String scannedResult = '';

  try {
    // Навигация на экран сканера
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QRScannerScreen(
          lineColor: lineColor,
          cancelButtonText: cancelButtonText,
          showFlashIcon: showFlashIcon,
        ),
      ),
    );

    if (result != null && result is String) {
      scannedResult = result;
    }
  } catch (e) {
    print('Ошибка при сканировании QR-кода: $e');
    scannedResult = '';
  }

  return scannedResult;
}

class QRScannerScreen extends StatefulWidget {
  final Color lineColor;
  final String cancelButtonText;
  final bool showFlashIcon;

  const QRScannerScreen({
    Key? key,
    required this.lineColor,
    required this.cancelButtonText,
    required this.showFlashIcon,
  }) : super(key: key);

  @override
  _QRScannerScreenState createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  late MobileScannerController controller;
  bool _isFlashOn = false;
  CameraFacing _currentFacing = CameraFacing.back;
  bool _isQRDetected = false;
  bool _isScanning = false;
  Timer? _scanTimer;
  String? _detectedQRValue;
  String?
      _lastProcessedQRValue; // Добавляем переменную для отслеживания последнего обработанного QR-кода

  @override
  void initState() {
    super.initState();
    controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    _scanTimer?.cancel();
    super.dispose();
  }

  // Функция для обработки обнаружения QR-кода
  void _onQRDetected(BarcodeCapture capture) {
    if (_isScanning) return; // Уже сканируем

    final List<Barcode> barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      if (barcode.rawValue != null) {
        // Проверяем, не тот же ли это QR-код, что уже обрабатывается
        if (_lastProcessedQRValue == barcode.rawValue) {
          return; // Игнорируем повторное обнаружение того же QR-кода
        }

        // Сохраняем значение QR-кода
        _detectedQRValue = barcode.rawValue;
        _lastProcessedQRValue = barcode.rawValue;

        // Устанавливаем флаг обнаружения
        setState(() {
          _isQRDetected = true;
        });

        // Запускаем таймер для сканирования через 1 секунду
        _scanTimer?.cancel();
        _scanTimer = Timer(Duration(seconds: 1), () {
          if (mounted && _isQRDetected && _detectedQRValue != null) {
            setState(() {
              _isScanning = true;
            });

            // Возвращаем результат и закрываем экран
            Navigator.pop(context, _detectedQRValue);
          }
        });

        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Сканирование QR-кода'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (widget.showFlashIcon)
            IconButton(
              icon: Icon(
                _isFlashOn ? Icons.flash_on : Icons.flash_off,
                color: Colors.white,
              ),
              onPressed: () async {
                await controller.toggleTorch();
                setState(() {
                  _isFlashOn = !_isFlashOn;
                });
              },
            ),
          IconButton(
            icon: Icon(
              _currentFacing == CameraFacing.front
                  ? Icons.camera_front
                  : Icons.camera_rear,
              color: Colors.white,
            ),
            onPressed: () async {
              await controller.switchCamera();
              setState(() {
                _currentFacing = _currentFacing == CameraFacing.back
                    ? CameraFacing.front
                    : CameraFacing.back;
              });
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Сканер камеры
          MobileScanner(controller: controller, onDetect: _onQRDetected),

          // Статичная рамка для сканирования по центру экрана
          Center(
            child: Container(
              width: 250,
              height: 250,
              child: Stack(
                children: [
                  // Верхний левый угол
                  Positioned(
                    top: 0,
                    left: 0,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color:
                                _isQRDetected ? Colors.green : widget.lineColor,
                            width: 5,
                          ),
                          left: BorderSide(
                            color:
                                _isQRDetected ? Colors.green : widget.lineColor,
                            width: 5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Верхний правый угол
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color:
                                _isQRDetected ? Colors.green : widget.lineColor,
                            width: 5,
                          ),
                          right: BorderSide(
                            color:
                                _isQRDetected ? Colors.green : widget.lineColor,
                            width: 5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Нижний левый угол
                  Positioned(
                    bottom: 0,
                    left: 0,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color:
                                _isQRDetected ? Colors.green : widget.lineColor,
                            width: 5,
                          ),
                          left: BorderSide(
                            color:
                                _isQRDetected ? Colors.green : widget.lineColor,
                            width: 5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Нижний правый угол
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color:
                                _isQRDetected ? Colors.green : widget.lineColor,
                            width: 5,
                          ),
                          right: BorderSide(
                            color:
                                _isQRDetected ? Colors.green : widget.lineColor,
                            width: 5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Текст инструкции
          Positioned(
            top: 100,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _isQRDetected
                      ? 'QR-код обнаружен! Сканирование...'
                      : 'Наведите камеру на QR-код',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),

          // Кнопка отмены
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: Text(
                  widget.cancelButtonText,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
