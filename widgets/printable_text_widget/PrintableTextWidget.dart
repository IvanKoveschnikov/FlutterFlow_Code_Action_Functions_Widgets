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

class PrintableTextWidget extends StatefulWidget {
  const PrintableTextWidget({
    super.key,
    this.width,
    this.height,
    this.textList,
    this.colorText,
    this.sizeText,
    this.speedText,
    this.fontWeight,
    this.nameFont,
    this.position = 'C', // L - Лево, R - Право, C - Центр
  });

  final double? width;
  final double? height;
  final List<String>? textList;
  final Color? colorText;
  final double? sizeText;
  final double? speedText;
  final double? fontWeight;
  final String? nameFont;
  final String position;

  @override
  State<PrintableTextWidget> createState() => _PrintableTextWidgetState();
}

class _PrintableTextWidgetState extends State<PrintableTextWidget>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  int _currentTextIndex = 0;
  int _currentCharIndex = 0;
  bool _isTyping = true;
  String _displayedText = '';

  @override
  void initState() {
    super.initState();
    _initializeAnimation();
    _startTypingAnimation();
  }

  void _initializeAnimation() {
    _animationController = AnimationController(
      duration: _getAnimationDuration(),
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.linear,
    ));
  }

  void _startTypingAnimation() {
    if (widget.textList == null || widget.textList!.isEmpty) {
      return;
    }

    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _updateText();
        _animationController.reset();
        _animationController.forward();
      }
    });

    _animationController.forward();
  }

  void _updateText() {
    if (widget.textList == null || widget.textList!.isEmpty) {
      return;
    }

    setState(() {
      if (_isTyping) {
        // Печатаем текст
        if (_currentCharIndex < widget.textList![_currentTextIndex].length) {
          _displayedText = widget.textList![_currentTextIndex]
              .substring(0, _currentCharIndex + 1);
          _currentCharIndex++;
        } else {
          // Текст напечатан, ждем немного и начинаем стирать
          _isTyping = false;
          _currentCharIndex = widget.textList![_currentTextIndex].length;
        }
      } else {
        // Стираем текст
        if (_currentCharIndex > 0) {
          _currentCharIndex--;
          _displayedText = widget.textList![_currentTextIndex]
              .substring(0, _currentCharIndex);
        } else {
          // Текст стерт, переходим к следующему
          _currentTextIndex = (_currentTextIndex + 1) % widget.textList!.length;
          _isTyping = true;
          _currentCharIndex = 0;
          _displayedText = '';
        }
      }
    });
  }

  Duration _getAnimationDuration() {
    final speed = widget.speedText ?? 50.0;
    final clampedSpeed = speed.clamp(0.0, 100.0);
    // 100 = 50ms, 0 = 500ms
    final delay = 500 - (clampedSpeed * 4.5);
    return Duration(milliseconds: delay.round());
  }

  FontWeight _getFontWeight() {
    final weight = widget.fontWeight ?? 4.0;
    final clampedWeight = weight.clamp(1.0, 9.0);

    switch (clampedWeight.round()) {
      case 1: return FontWeight.w100;
      case 2: return FontWeight.w200;
      case 3: return FontWeight.w300;
      case 4: return FontWeight.w400;
      case 5: return FontWeight.w500;
      case 6: return FontWeight.w600;
      case 7: return FontWeight.w700;
      case 8: return FontWeight.w800;
      case 9: return FontWeight.w900;
      default: return FontWeight.w400;
    }
  }

  String? _getFontFamily() {
    return widget.nameFont?.isNotEmpty == true ? widget.nameFont : null;
  }

  @override
  void didUpdateWidget(PrintableTextWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.speedText != widget.speedText) {
      _animationController.duration = _getAnimationDuration();
      if (_animationController.isAnimating) {
        _animationController.stop();
        _animationController.reset();
        _animationController.forward();
      }
    }

    if (oldWidget.textList != widget.textList) {
      _currentTextIndex = 0;
      _currentCharIndex = 0;
      _isTyping = true;
      _displayedText = '';
      _animationController.duration = _getAnimationDuration();
      if (_animationController.isAnimating) {
        _animationController.stop();
        _animationController.reset();
        _animationController.forward();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      alignment: _getAlignment(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _displayedText,
            style: TextStyle(
              color: widget.colorText ?? Colors.black,
              fontSize: widget.sizeText ?? 16.0,
              fontFamily: _getFontFamily(),
              fontWeight: _getFontWeight(),
            ),
            textAlign: _getTextAlign(),
          ),
          SizedBox(
            width: 2, // Толщина курсора
            height: (widget.sizeText ?? 16.0) + 4,
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (_, __) {
                return Opacity(
                  opacity: _animation.value, // Мигание курсора
                  child: ColoredBox(color: widget.colorText ?? Colors.black),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  AlignmentGeometry _getAlignment() {
    switch (widget.position) {
      case 'L': return Alignment.centerLeft;
      case 'R': return Alignment.centerRight;
      default: return Alignment.center;
    }
  }

  TextAlign _getTextAlign() {
    switch (widget.position) {
      case 'L': return TextAlign.left;
      case 'R': return TextAlign.right;
      default: return TextAlign.center;
    }
  }
}
