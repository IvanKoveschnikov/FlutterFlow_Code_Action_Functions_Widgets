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

import 'package:mobile_scanner/mobile_scanner.dart';

class ScannerQrCode extends StatefulWidget {
  const ScannerQrCode({
    super.key,
    this.width,
    this.height,
  });

  final double? width;
  final double? height;

  @override
  State<ScannerQrCode> createState() => _ScannerQrCodeState();
}

class _ScannerQrCodeState extends State<ScannerQrCode> {
  final ValueNotifier<String> resultat = ValueNotifier<String>('');
  late MobileScannerController _controller;
  bool lantern = false;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController();
  }

  void toggleLantern() {
    setState(() {
      lantern = !lantern;
      _controller.toggleTorch();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: widget.width ?? double.infinity,
          height: widget.height ?? double.infinity,
          child: MobileScanner(
            controller: _controller,
            onDetect: (BarcodeCapture barcodeCapture) {
              if (barcodeCapture.barcodes.isNotEmpty) {
                var barcode = barcodeCapture.barcodes.first;
                if (barcode.rawValue != null) {
                  final result = barcode.rawValue!;
                  resultat.value = result;
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Сканирование завершено!')),
                  );
                  Navigator.pop(context, result); // Возвращаем результат навигацией назад
                }
              }
            },
          ),
        ),
        ValueListenableBuilder<String>(
          valueListenable: resultat,
          builder: (context, result, _) {
            if (result.isNotEmpty) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                         Text(
                          'Результат',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.check_circle_outline, color: Colors.green),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey[200],
                      ),
                      child: Text(
                        result,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              );
            } else {
              return const SizedBox();
            }
          },
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: IconButton(
            icon: Icon(
              lantern ? Icons.flash_on : Icons.flash_off,
              color: lantern ? Colors.amber : Colors.grey,
              size: 42,
            ),
            onPressed: toggleLantern,
            tooltip: lantern ? 'Выключить фонарик' : 'Включить фонарик',
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
