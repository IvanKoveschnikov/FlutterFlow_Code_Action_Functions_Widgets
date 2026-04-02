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

import 'package:dotted_border/dotted_border.dart';

class ContainerPunctir extends StatefulWidget {
  const ContainerPunctir({
    super.key,
    this.width,
    this.height,
    this.radiusContainer = 0.0,
    this.colorDottedBorder = const Color.fromARGB(130, 50, 50, 49),
    this.widtthDottedBorder = 1.5,
    this.colorBackground = Colors.transparent,
    this.paddingLeft = 0.0,
    this.paddingRight = 0.0,
    this.paddingTop = 0.0,
    this.paddingBottom = 0.0,
    this.icon,
    this.paddingLeftIcon = 0.0,
    this.paddingRightIcon = 0.0,
    this.paddingTopIcon = 0.0,
    this.paddingBottomIcon = 0.0,
    this.text1,
    this.paddingLeftText1 = 0.0,
    this.paddingRightText1 = 0.0,
    this.paddingTopText1 = 0.0,
    this.paddingBottomText1 = 0.0,
    this.colorText1 = Colors.black,
    this.sizeText1 = 14.0,
    this.positionText1 = "center",
    this.fontWeightText1 = "w400",
    this.text2,
    this.paddingLeftText2 = 0.0,
    this.paddingRightText2 = 0.0,
    this.paddingTopText2 = 0.0,
    this.paddingBottomText2 = 0.0,
    this.colorText2 = Colors.black,
    this.sizeText2 = 11.0,
    this.positionText2 = "center",
    this.fontWeightText2 = "w300",
    this.containerPosition = "center",
  });

  final double? width;
  final double? height;
  final double radiusContainer;
  final Color colorDottedBorder;
  final double widtthDottedBorder;
  final Color colorBackground;
  final double paddingLeft;
  final double paddingRight;
  final double paddingTop;
  final double paddingBottom;
  final Widget? icon;
  final double paddingLeftIcon;
  final double paddingRightIcon;
  final double paddingTopIcon;
  final double paddingBottomIcon;
  final String? text1;
  final double paddingLeftText1;
  final double paddingRightText1;
  final double paddingTopText1;
  final double paddingBottomText1;
  final Color colorText1;
  final double sizeText1;
  final String positionText1;
  final String fontWeightText1;
  final String? text2;
  final double paddingLeftText2;
  final double paddingRightText2;
  final double paddingTopText2;
  final double paddingBottomText2;
  final Color colorText2;
  final double sizeText2;
  final String positionText2;
  final String fontWeightText2;
  final String containerPosition;

  @override
  State<ContainerPunctir> createState() => _ContainerPunctirState();
}

class _ContainerPunctirState extends State<ContainerPunctir> {
  FontWeight _getFontWeight(String fontWeight) {
    switch (fontWeight) {
      case 'w100': return FontWeight.w100;
      case 'w200': return FontWeight.w200;
      case 'w300': return FontWeight.w300;
      case 'w400': return FontWeight.w400;
      case 'w500': return FontWeight.w500;
      case 'w600': return FontWeight.w600;
      case 'w700': return FontWeight.w700;
      case 'w800': return FontWeight.w800;
      case 'w900': return FontWeight.w900;
      default: return FontWeight.w400;
    }
  }

  @override
  Widget build(BuildContext context) {
    MainAxisAlignment containerAlignment;
    switch (widget.containerPosition) {
      case "left": containerAlignment = MainAxisAlignment.start; break;
      case "right": containerAlignment = MainAxisAlignment.end; break;
      default: containerAlignment = MainAxisAlignment.center; break;
    }

    TextAlign textAlign1;
    switch (widget.positionText1) {
      case "left": textAlign1 = TextAlign.left; break;
      case "right": textAlign1 = TextAlign.right; break;
      default: textAlign1 = TextAlign.center; break;
    }

    TextAlign textAlign2;
    switch (widget.positionText2) {
      case "left": textAlign2 = TextAlign.left; break;
      case "right": textAlign2 = TextAlign.right; break;
      default: textAlign2 = TextAlign.center; break;
    }

    return DottedBorder(
      color: widget.colorDottedBorder,
      strokeWidth: widget.widtthDottedBorder,
      dashPattern: const [6, 3],
      borderType: BorderType.RRect,
      radius: Radius.circular(widget.radiusContainer),
      child: Container(
        width: widget.width ?? double.infinity,
        height: widget.height ?? 60.0,
        color: widget.colorBackground,
        padding: EdgeInsets.only(
          left: widget.paddingLeft,
          right: widget.paddingRight,
          top: widget.paddingTop,
          bottom: widget.paddingBottom,
        ),
        child: Row(
          mainAxisAlignment: containerAlignment,
          children: [
            if (widget.icon != null)
              Padding(
                padding: EdgeInsets.only(
                  left: widget.paddingLeftIcon,
                  right: widget.paddingRightIcon,
                  top: widget.paddingTopIcon,
                  bottom: widget.paddingBottomIcon,
                ),
                child: widget.icon,
              ),
            if (widget.text1 != null || widget.text2 != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.text1 != null)
                    Padding(
                      padding: EdgeInsets.only(
                        left: widget.paddingLeftText1,
                        right: widget.paddingRightText1,
                        top: widget.paddingTopText1,
                        bottom: widget.paddingBottomText1,
                      ),
                      child: Text(
                        widget.text1!,
                        textAlign: textAlign1,
                        style: TextStyle(
                          fontSize: widget.sizeText1,
                          color: widget.colorText1,
                          fontWeight: _getFontWeight(widget.fontWeightText1),
                        ),
                      ),
                    ),
                  if (widget.text2 != null)
                    Padding(
                      padding: EdgeInsets.only(
                        left: widget.paddingLeftText2,
                        right: widget.paddingRightText2,
                        top: widget.paddingTopText2,
                        bottom: widget.paddingBottomText2,
                      ),
                      child: Text(
                        widget.text2!,
                        textAlign: textAlign2,
                        style: TextStyle(
                          fontSize: widget.sizeText2,
                          color: widget.colorText2,
                          fontWeight: _getFontWeight(widget.fontWeightText2),
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
