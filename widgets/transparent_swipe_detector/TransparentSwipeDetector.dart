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

import 'package:flutter/gestures.dart';

class TransparentSwipeDetector extends StatefulWidget {
  final double width;
  final double height;

  const TransparentSwipeDetector({
    Key? key,
    this.width = double.infinity,
    this.height = double.infinity,
  }) : super(key: key);

  @override
  _TransparentSwipeDetectorState createState() =>
      _TransparentSwipeDetectorState();
}

class _TransparentSwipeDetectorState extends State<TransparentSwipeDetector> {
  double _normalizePosition(double position, double maxWidth) {
    if (maxWidth <= 0) return 0.0;

    final center = maxWidth / 2;
    final offset = position - center;
    final normalized = offset / center;
    return normalized.clamp(-1.0, 1.0); // Ограничиваем значение от -1.0 до 1.0
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: GestureDetector(
        // Используем onPanUpdate для отслеживания перемещения пальца.
        onPanUpdate: (details) {
          final RenderBox? box = context.findRenderObject() as RenderBox?;
          if (box != null && box.hasSize) {
            final size = box.size;
            final localDx = box
                .globalToLocal(details.globalPosition)
                .dx; // Получаем положение по оси X
            final normalized = _normalizePosition(
                localDx, size.width); // Нормализуем положение

            // Обновляем состояние App State с новым значением
            FFAppState().update(() {
              FFAppState().SwipePositionX = normalized;
            });
          }
        },
        onTap: () {
          // Пропускаем события нажатия, не обрабатываем их здесь
        },
        onPanEnd: (details) {
          // Можно обработать окончание свайпа, если это необходимо
        },
        // Убедитесь, что контейнер не блокирует взаимодействие с другими видами
        child: Container(
          color: Colors.transparent, // Прозрачный контейнер
        ),
      ),
    );
  }
}
