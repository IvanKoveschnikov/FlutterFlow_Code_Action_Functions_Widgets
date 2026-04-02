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

import 'dart:ui';

class ContainerBlurCustomWidget extends StatefulWidget {
  const ContainerBlurCustomWidget({
    super.key,
    this.width,
    this.height,
    this.color,
    this.blur,
    this.radius,
    this.text,
    this.colorText,
    this.sizeText,
    this.padding,
  });

  final double? width;
  final double? height;
  final Color? color;
  final double? blur;
  final double? radius;
  final String? text;
  final Color? colorText;
  final double? sizeText;
  final double? padding;

  @override
  State<ContainerBlurCustomWidget> createState() =>
      _ContainerBlurCustomWidgetState();
}

class _ContainerBlurCustomWidgetState extends State<ContainerBlurCustomWidget> {
  @override
  Widget build(BuildContext context) {
    final double paddingValue = widget.padding ?? 8.0;

    final Widget? textWidget = widget.text != null
        ? Text(
            widget.text!,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: widget.colorText ?? Colors.black,
              fontSize: widget.sizeText ?? 14.0,
              height: 1.0,
            ),
          )
        : null;

    return IntrinsicWidth(
      child: IntrinsicHeight(
        child: Stack(
          alignment: Alignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(widget.radius ?? 0),
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: widget.blur ?? 0,
                  sigmaY: widget.blur ?? 0,
                ),
                child: Container(
                  width: widget.width,
                  height: widget.height,
                  constraints: BoxConstraints(
                    minWidth: widget.width ?? 0,
                    minHeight: widget.height ?? 0,
                  ),
                  decoration: BoxDecoration(
                    color: widget.color ?? Colors.transparent,
                    borderRadius: BorderRadius.circular(widget.radius ?? 0),
                  ),
                  child: widget.width != null || widget.height != null
                      ? null
                      : Visibility(
                          visible: false,
                          maintainSize: true,
                          maintainAnimation: true,
                          maintainState: true,
                          child: Padding(
                            padding: EdgeInsets.all(paddingValue),
                            child: textWidget,
                          ),
                        ),
                ),
              ),
            ),
            if (textWidget != null)
              Padding(
                padding: EdgeInsets.all(paddingValue),
                child: textWidget,
              ),
          ],
        ),
      ),
    );
  }
}
