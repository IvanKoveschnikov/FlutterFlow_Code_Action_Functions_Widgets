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
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:io';
import 'package:flutter_svg/svg.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class QrcodeGeneratorWithFrame extends StatefulWidget {
  const QrcodeGeneratorWithFrame({
    super.key,
    this.width, // Ширина контейнера виджета
    this.height, // Высота контейнера виджета
    this.img, // Путь к изображению рамки (SVG или PNG)
    required this.frameWidth, // Ширина области отображения рамки/QR-кода
    required this.frameHeight, // Высота области отображения рамки/QR-кода
    this.qrX, // Позиция QR-кода по оси X
    this.qrY, // Позиция QR-кода по оси Y
    required this.sizeQRCode, // Размер QR-кода
    this.qrData, // Данные для генерации QR-кода
    required this.size, // Общий размер (не используется в текущей реализации)
    this.backgroundColor, // Цвет фона QR-кода
    this.dotColor, // Цвет точек QR-кода
    required this.borderColor, // Цвет границы рамки
    this.logoPath, // Путь к изображению логотипа внутри QR-кода
    this.logoBytes, // Байты изображения логотипа внутри QR-кода (имеет приоритет над logoPath)
    required this.logoSize, // Размер логотипа внутри QR-кода
    required this.style, // Стиль QR-кода (угловатый или скругленный)
    required this.levelError, // Уровень коррекции ошибок QR-кода
    required this.qrCodeId, // Уникальный идентификатор QR-кода
    this.actionSave, // Коллбэк, вызываемый после успешного сохранения
    this.text, // Текст для отображения поверх QR-кода
    this.textColor = Colors.black, // Цвет текста
    this.textX, // Позиция текста по оси X
    this.textY, // Позиция текста по оси Y
    this.textFontSize = 16.0, // Размер шрифта текста
    this.colorFrame, // Цвет для замены первого обнаруженного цвета в SVG-файле рамки.
    this.colorFrame2, // Цвет для замены второго обнаруженного цвета в SVG-файле рамки
    this.colorFrame3, // Цвет для замены третьего обнаруженного цвета в SVG-файле рамки
    this.activated, // Параметр для запуска процесса генерации и сохранения QR-кода (true - запускает, false/null - нет)
    this.imgBytes, // Изображение для наложения на рамку
    this.imgBytesWidth, // Ширина изображения
    this.imgBytesHeight, // Высота изображения
    this.imgBytesX, // Позиция изображения по оси X
    this.imgBytesY, // Позиция изображения по оси Y
    this.title, // Текст заголовка
    this.titleColor = Colors.black, // Цвет заголовка
    this.titleFontSize = 16.0, // Размер шрифта заголовка
    this.titleX, // Позиция заголовка по оси X
    this.titleY, // Позиция заголовка по оси Y
    this.gradientActivate, // Параметр для активации градиента на первом цвете рамки
  });

  final String? text;
  final Color textColor;
  final double? textX;
  final double? textY;
  final double textFontSize;

  final double? width;
  final double? height;
  final String? img;
  final double frameWidth;
  final double frameHeight;
  final double? qrX;
  final double? qrY;
  final double sizeQRCode;
  final String? qrData;
  final double size;
  final Color? backgroundColor;
  final Color? dotColor;
  final Color borderColor;
  final String? logoPath;
  final FFUploadedFile? logoBytes;
  final double logoSize;
  final LocalQrStyle style;
  final String levelError;
  final String qrCodeId;
  final Future Function()? actionSave;
  final Color? colorFrame; // Первый цвет для рамки в SVG
  final Color? colorFrame2; // Второй цвет для рамки в SVG
  final Color? colorFrame3; // Третий цвет для рамки в SVG
  final bool? activated; // Параметр для запуска процесса генерации и сохранения
  final FFUploadedFile? imgBytes; // Изображение для наложения на рамку
  final double? imgBytesWidth; // Ширина изображения
  final double? imgBytesHeight; // Высота изображения
  final double? imgBytesX; // Позиция изображения по оси X
  final double? imgBytesY; // Позиция изображения по оси Y
  final String? title; // Текст заголовка
  final Color titleColor; // Цвет заголовка
  final double titleFontSize; // Размер шрифта заголовка
  final double? titleX; // Позиция заголовка по оси X
  final double? titleY; // Позиция заголовка по оси Y
  final bool? gradientActivate; // Параметр для активации градиента на первом цвете рамки

  @override
  State<QrcodeGeneratorWithFrame> createState() =>
      _QrcodeGeneratorWithFrameState();
}

class _QrcodeGeneratorWithFrameState extends State<QrcodeGeneratorWithFrame> {
  final GlobalKey _repaintBoundaryKey = GlobalKey();
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String errorMessage = '';
  bool isProcessing = false;
  String? _modifiedSvgString;
  bool _isSvgLoading = false;

  // Добавляем переменные для хранения обнаруженных цветов
  List<String> _detectedColors = [];

  @override
  void initState() {
    super.initState();
    if (widget.img != null &&
        widget.img!.isNotEmpty &&
        widget.img!.endsWith('.svg') &&
        (widget.colorFrame != null ||
            widget.colorFrame2 != null ||
            widget.colorFrame3 != null)) {
      _loadAndAnalyzeSvg();
    }
  }

  @override
  void didUpdateWidget(QrcodeGeneratorWithFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Проверяем изменения в параметрах SVG
    if (widget.img != oldWidget.img ||
        widget.colorFrame != oldWidget.colorFrame ||
        widget.colorFrame2 != oldWidget.colorFrame2 ||
        widget.colorFrame3 != oldWidget.colorFrame3) {
      if (widget.img != null &&
          widget.img!.isNotEmpty &&
          widget.img!.endsWith('.svg') &&
          (widget.colorFrame != null ||
              widget.colorFrame2 != null ||
              widget.colorFrame3 != null)) {
        _loadAndAnalyzeSvg();
      } else {
        setState(() {
          _modifiedSvgString = null;
          _detectedColors = [];
        });
      }
    }

    // НОВАЯ ЛОГИКА: Отслеживание изменения параметра 'activated'
    // Если предыдущее значение было null или false, а новое значение - true,
    // запускаем процесс генерации и сохранения QR-кода
    if (oldWidget.activated == null || oldWidget.activated == false) {
      if (widget.activated == true) {
        saveQrCodeToFirebase();
      }
    }
  }

  Future<void> _loadAndAnalyzeSvg() async {
    if (widget.img == null || !widget.img!.endsWith('.svg')) {
      return;
    }

    setState(() {
      _isSvgLoading = true;
      _modifiedSvgString = null;
    });

    try {
      // Загружаем SVG из кэша или из сети
      final file = await DefaultCacheManager().getSingleFile(widget.img!);
      final svgContent = await file.readAsString();

      // Анализируем SVG и определяем используемые цвета
      _detectedColors = _extractColorsFromSvg(svgContent);

      // Модифицируем SVG
      _modifiedSvgString = _modifySvgColors(svgContent, _detectedColors);

      setState(() {
        _isSvgLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Ошибка при обработке SVG: $e';
        _isSvgLoading = false;
      });
    }
  }

  List<String> _extractColorsFromSvg(String svgContent) {
    Set<String> colors = {};
    final fillRegExp = RegExp(r'fill="(#[0-9a-fA-F]{3,8}|[a-zA-Z]+)"');
    fillRegExp.allMatches(svgContent).forEach((match) {
      if (match.group(1) != null && match.group(1) != "none") {
        colors.add(match.group(1)!);
      }
    });

    final strokeRegExp = RegExp(r'stroke="(#[0-9a-fA-F]{3,8}|[a-zA-Z]+)"');
    strokeRegExp.allMatches(svgContent).forEach((match) {
      if (match.group(1) != null && match.group(1) != "none") {
        colors.add(match.group(1)!);
      }
    });

    final styleFillRegExp = RegExp(r'fill:(#[0-9a-fA-F]{3,8}|[a-zA-Z]+)');
    styleFillRegExp.allMatches(svgContent).forEach((match) {
      if (match.group(1) != null && match.group(1) != "none") {
        colors.add(match.group(1)!);
      }
    });

    final styleStrokeRegExp = RegExp(r'stroke:(#[0-9a-fA-F]{3,8}|[a-zA-Z]+)');
    styleStrokeRegExp.allMatches(svgContent).forEach((match) {
      if (match.group(1) != null && match.group(1) != "none") {
        colors.add(match.group(1)!);
      }
    });

    return colors
        .where((color) =>
            color != "transparent" &&
            color != "none" &&
            color != "#ffffff" &&
            color != "white")
        .toList();
  }

  String _modifySvgColors(String svgContent, List<String> detectedColors) {
    if (widget.gradientActivate == true &&
        detectedColors.isNotEmpty &&
        widget.colorFrame != null) {
      final gradientId = 'color1_gradient';
      final hexColor =
          '#${widget.colorFrame!.value.toRadixString(16).substring(2)}';

      final gradientDef = '''
      <defs>
        <linearGradient id="$gradientId" x1="0%" y1="100%" x2="0%" y2="0%">
          <stop offset="0%" style="stop-color:$hexColor;stop-opacity:1" />
          <stop offset="100%" style="stop-color:$hexColor;stop-opacity:0" />
        </linearGradient>
      </defs>
      ''';

      String modifiedSvg = svgContent;
      if (!modifiedSvg.contains('<defs>')) {
        modifiedSvg = modifiedSvg.replaceFirst('>', '>$gradientDef');
      } else {
        modifiedSvg =
            modifiedSvg.replaceFirst('</defs>', '$gradientDef</defs>');
      }

      String result = _replaceSpecificColor(
          modifiedSvg, detectedColors[0], 'url(#$gradientId)');

      // Обработка остальных цветов
      if (detectedColors.length >= 2 && widget.colorFrame2 != null) {
        String hexColor2 =
            '#${widget.colorFrame2!.value.toRadixString(16).substring(2)}';
        result = _replaceSpecificColor(result, detectedColors[1], hexColor2);
      }
      if (detectedColors.length >= 3 && widget.colorFrame3 != null) {
        String hexColor3 =
            '#${widget.colorFrame3!.value.toRadixString(16).substring(2)}';
        result = _replaceSpecificColor(result, detectedColors[2], hexColor3);
      }
      return result;
    }

    if (detectedColors.isEmpty ||
        (widget.colorFrame == null &&
            widget.colorFrame2 == null &&
            widget.colorFrame3 == null)) {
      return svgContent;
    }

    String result = svgContent;

    if (detectedColors.length >= 1 && widget.colorFrame != null) {
      String hexColor =
          '#${widget.colorFrame!.value.toRadixString(16).substring(2)}';
      result = _replaceSpecificColor(result, detectedColors[0], hexColor);
    }
    if (detectedColors.length >= 2 && widget.colorFrame2 != null) {
      String hexColor2 =
          '#${widget.colorFrame2!.value.toRadixString(16).substring(2)}';
      result = _replaceSpecificColor(result, detectedColors[1], hexColor2);
    }
    if (detectedColors.length >= 3 && widget.colorFrame3 != null) {
      String hexColor3 =
          '#${widget.colorFrame3!.value.toRadixString(16).substring(2)}';
      result = _replaceSpecificColor(result, detectedColors[2], hexColor3);
    }

    return result;
  }

  String _replaceSpecificColor(
    String svgContent,
    String originalColor,
    String newColor,
  ) {
    svgContent = svgContent.replaceAll('fill="$originalColor"', 'fill="$newColor"');
    svgContent = svgContent.replaceAll('stroke="$originalColor"', 'stroke="$newColor"');
    svgContent = svgContent.replaceAll('fill:$originalColor', 'fill:$newColor');
    svgContent = svgContent.replaceAll('stroke:$originalColor', 'stroke:$newColor');
    return svgContent;
  }

  int getErrorCorrectionLevel(String level) {
    switch (level) {
      case 'L': return QrErrorCorrectLevel.L;
      case 'M': return QrErrorCorrectLevel.M;
      case 'Q': return QrErrorCorrectLevel.Q;
      case 'H': return QrErrorCorrectLevel.H;
      default: return QrErrorCorrectLevel.M;
    }
  }

  Widget? generateQRCode() {
    if (widget.sizeQRCode <= 0 ||
        widget.qrData == null ||
        widget.qrData!.isEmpty) {
      return null;
    }

    final backgroundColor = widget.backgroundColor ?? const Color(0xFFE5E7EF);
    final dotColor = widget.dotColor ?? const Color(0xFF1E1E1E);

    ImageProvider? logoImage;
    if (widget.logoBytes != null && widget.logoBytes!.bytes != null && widget.logoBytes!.bytes!.isNotEmpty) {
      logoImage = MemoryImage(widget.logoBytes!.bytes!);
    } else if (widget.logoPath != null && widget.logoPath!.isNotEmpty) {
      logoImage = _getLogoImage(widget.logoPath!);
    }

    return Container(
      color: backgroundColor,
      child: PrettyQr(
        data: widget.qrData!,
        size: widget.sizeQRCode,
        elementColor: dotColor,
        roundEdges: widget.style == LocalQrStyle.rounded,
        errorCorrectLevel: getErrorCorrectionLevel(widget.levelError),
        image: logoImage,
      ),
    );
  }

  Widget? generateText() {
    if (widget.text == null || widget.text!.isEmpty) return null;
    return Text(
      widget.text!,
      style: TextStyle(
        color: widget.textColor,
        fontSize: widget.textFontSize,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget? generateImage() {
    if (widget.imgBytes == null || widget.imgBytes!.bytes == null) return null;
    return Image.memory(
      widget.imgBytes!.bytes!,
      width: widget.imgBytesWidth,
      height: widget.imgBytesHeight,
      fit: BoxFit.fill,
    );
  }

  Widget? generateTitle() {
    if (widget.title == null || widget.title!.isEmpty) return null;
    return Text(
      widget.title!,
      style: TextStyle(
        color: widget.titleColor,
        fontSize: widget.titleFontSize,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  ImageProvider? _getLogoImage(String path) {
    return NetworkImage(path);
  }

  Widget _buildImageWidget(String? path) {
    if (path == null || path.isEmpty) return const SizedBox.shrink();

    if (path.endsWith('.svg')) {
      if (_modifiedSvgString != null) {
        return SvgPicture.string(
          _modifiedSvgString!,
          fit: BoxFit.contain,
          placeholderBuilder: (context) => const Center(child: CircularProgressIndicator()),
        );
      } else if (_isSvgLoading) {
        return const Center(child: CircularProgressIndicator());
      } else {
        return SvgPicture.network(
          path,
          fit: BoxFit.contain,
          placeholderBuilder: (context) => const Center(child: CircularProgressIndicator()),
        );
      }
    } else {
      return Image.network(
        path,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => const Center(child: Text('Ошибка загрузки')),
      );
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
      if (widget.actionSave != null) {
        await widget.actionSave!();
      }
    } catch (e) {
      setState(() => errorMessage = 'Ошибка сохранения: $e');
    } finally {
      setState(() => isProcessing = false);
    }
  }

  Future<void> _saveQRCodeData() async {
    try {
      RenderObject? renderObject = _repaintBoundaryKey.currentContext?.findRenderObject();

      if (renderObject is RenderRepaintBoundary) {
        final devicePixelRatio = MediaQuery.of(context).devicePixelRatio * 10;

        final ui.Image image = await renderObject.toImage(pixelRatio: devicePixelRatio);
        final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);

        if (byteData == null) throw Exception("Ошибка преобразования изображения");

        final pngBytes = byteData.buffer.asUint8List();
        String filePath = 'qr_codes/${widget.qrCodeId}.png';
        final storageRef = _storage.ref().child(filePath);
        
        await storageRef.putData(
          pngBytes,
          SettableMetadata(contentType: 'image/png'),
        );
        String downloadUrl = await storageRef.getDownloadURL();
        String URLLink = 'https://cardqard.ru/product?refQRCode=${widget.qrCodeId}'; // Change base URL as needed

        await _firestore.collection('qr_codes').doc(widget.qrCodeId).set({
          'qrCodeId': widget.qrCodeId,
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
              qrCodeId: widget.qrCodeId,
              linkURL: URLLink,
            ),
          );
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('QR-код успешно сгенерирован'),
            backgroundColor: const Color(0xFF3d9f66),
            behavior: SnackBarBehavior.floating,
            elevation: 6.0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
            margin: const EdgeInsets.all(16.0),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      setState(() => errorMessage = 'Ошибка генерации QR-кода: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final double qrX = widget.qrX ?? (widget.frameWidth - widget.sizeQRCode) / 2;
    final double qrY = widget.qrY ?? (widget.frameHeight - widget.sizeQRCode) / 2;

    final double textX = widget.textX ?? (widget.frameWidth / 2);
    final double textY = widget.textY ?? (widget.frameHeight / 2);

    final alignX = (textX / (widget.frameWidth / 2)) - 1;
    final alignY = (textY / (widget.frameHeight / 2)) - 1;

    return IgnorePointer(
      ignoring: true,
      child: Container(
        width: widget.width ?? widget.frameWidth,
        height: widget.height ?? widget.frameHeight,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RepaintBoundary(
              key: _repaintBoundaryKey,
              child: PhysicalModel(
                color: Colors.transparent,
                clipBehavior: Clip.antiAlias,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: widget.frameWidth,
                  height: widget.img == null || widget.img!.isEmpty
                      ? widget.frameWidth
                      : widget.frameHeight,
                  child: SizedBox(
                    width: widget.frameWidth,
                    height: widget.frameHeight,
                    child: Stack(
                      children: [
                        if (widget.imgBytes != null && widget.imgBytes!.bytes != null)
                          Positioned(
                            left: widget.imgBytesX ?? 0,
                            top: widget.imgBytesY ?? 0,
                            child: generateImage()!,
                          ),
                        if (widget.img != null && widget.img!.isNotEmpty)
                          Positioned.fill(
                            child: _buildImageWidget(widget.img),
                          )
                        else
                          Center(
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: Container(
                                width: 320,
                                height: 320,
                                child: FittedBox(
                                  fit: BoxFit.contain,
                                  child: generateQRCode() ?? const SizedBox.shrink(),
                                ),
                              ),
                            ),
                          ),
                        if (widget.title != null && widget.title!.isNotEmpty)
                          Align(
                            alignment: Alignment(
                              (widget.titleX ?? (widget.frameWidth / 2)) / (widget.frameWidth / 2) - 1,
                              (widget.titleY ?? (widget.frameHeight / 2)) / (widget.frameHeight / 2) - 1,
                            ),
                            child: generateTitle()!,
                          ),
                        if (widget.text != null && widget.text!.isNotEmpty)
                          Align(
                            alignment: Alignment(alignX, alignY),
                            child: generateText()!,
                          ),
                        if (widget.img != null &&
                            widget.img!.isNotEmpty &&
                            generateQRCode() != null)
                          Positioned(
                              left: qrX, top: qrY, child: generateQRCode()!),
                      ],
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
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
