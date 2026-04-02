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

import 'dart:async';

class TimerWidgetNoSeconds extends StatefulWidget {
  const TimerWidgetNoSeconds({
    super.key,
    this.width,
    this.height,
    this.dTend,
    this.colorTime,
    this.size,
  });
  
  final double? width;
  final double? height;
  final DateTime? dTend;
  final Color? colorTime;
  final double? size;
  
  @override
  State<TimerWidgetNoSeconds> createState() => _TimerWidgetNoSecondsState();
}

class _TimerWidgetNoSecondsState extends State<TimerWidgetNoSeconds> {
  Timer? _timer;
  Duration _remainingTime = Duration.zero;

  @override
  void initState() {
    super.initState();
    _calculateRemainingTime();
    _startTimer();
  }

  @override
  void didUpdateWidget(TimerWidgetNoSeconds oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dTend != widget.dTend) {
      _calculateRemainingTime();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _calculateRemainingTime() {
    if (widget.dTend == null) {
      _remainingTime = Duration.zero;
      return;
    }
    final now = DateTime.now();
    if (widget.dTend!.isAfter(now)) {
      _remainingTime = widget.dTend!.difference(now);
    } else {
      _remainingTime = Duration.zero;
    }
    setState(() {});
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _calculateRemainingTime();
    });
  }

  String _formatTime() {
    // Получаем часы и минуты из оставшегося времени
    final hours = _remainingTime.inHours;
    final minutes = _remainingTime.inMinutes.remainder(60);

    // Форматируем отображение в зависимости от оставшегося времени
    if (hours > 0) {
      // Если есть часы: h:mm
      return '$hours:${minutes.toString().padLeft(2, '0')}';
    } else {
      // Если только минуты: m
      return '$minutes';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Параметры с значениями по умолчанию
    final double fontSize = widget.size ?? 36.0;
    final Color timeColor = widget.colorTime ?? Colors.white;

    // Получаем отформатированное время
    final timeText = _formatTime();

    // Создаем оболочку, которая будет автоматически подстраиваться под содержимое
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.transparent,
          child: IntrinsicWidth(
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.all(1.0),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      timeText,
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.bold,
                        color: timeColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
