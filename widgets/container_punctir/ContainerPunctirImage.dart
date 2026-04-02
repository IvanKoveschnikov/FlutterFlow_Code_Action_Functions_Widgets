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

class ContainerPunctirImage extends StatefulWidget {
  const ContainerPunctirImage({
    super.key,
    this.width,
    this.height,
    this.imageLogo,
    this.textLogoURL,
    this.imageLogoPaddingLeft,
    this.imageLogoPaddingRight,
    this.imageLogoPaddingTop,
    this.imageLogoPaddingBottom,
    this.textLogoURLPaddingLeft,
    this.textLogoURLPaddingRight,
    this.textLogoURLPaddingTop,
    this.textLogoURLPaddingBottom,
    this.iconLeft,
    this.leftIconPaddingLeft,
    this.leftIconPaddingRight,
    this.leftIconPaddingTop,
    this.leftIconPaddingBottom,
    this.iconRight,
    this.rightIconPaddingLeft,
    this.rightIconPaddingRight,
    this.rightIconPaddingTop,
    this.rightIconPaddingBottom,
    this.dottedBorderColor,
    this.dottedBorderWeight,
    this.containerRadius,
    this.backgroundColor,
    this.paddingLeft,
    this.paddingRight,
    this.paddingTop,
    this.paddingBottom,
    this.textLogoURLColor,
    this.textLogoURLSize,
    this.positionTextLogoURL,
    this.fontWeightTextLogoURL,
    this.containerPosition,
  });

  final double? width;
  final double? height;
  final String? imageLogo;
  final String? textLogoURL;
  final double? imageLogoPaddingLeft;
  final double? imageLogoPaddingRight;
  final double? imageLogoPaddingTop;
  final double? imageLogoPaddingBottom;
  final double? textLogoURLPaddingLeft;
  final double? textLogoURLPaddingRight;
  final double? textLogoURLPaddingTop;
  final double? textLogoURLPaddingBottom;
  final Widget? iconLeft;
  final double? leftIconPaddingLeft;
  final double? leftIconPaddingRight;
  final double? leftIconPaddingTop;
  final double? leftIconPaddingBottom;
  final Widget? iconRight;
  final double? rightIconPaddingLeft;
  final double? rightIconPaddingRight;
  final double? rightIconPaddingTop;
  final double? rightIconPaddingBottom;
  final Color? dottedBorderColor;
  final double? dottedBorderWeight;
  final double? containerRadius;
  final Color? backgroundColor;
  final double? paddingLeft;
  final double? paddingRight;
  final double? paddingTop;
  final double? paddingBottom;
  final Color? textLogoURLColor;
  final double? textLogoURLSize;
  final String? positionTextLogoURL;
  final String? fontWeightTextLogoURL;
  final String? containerPosition;

  @override
  State<ContainerPunctirImage> createState() => _ContainerPunctirImageState();
}

class _ContainerPunctirImageState extends State<ContainerPunctirImage> {
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: widget.containerPosition == 'left'
          ? Alignment.centerLeft
          : widget.containerPosition == 'right'
              ? Alignment.centerRight
              : Alignment.center,
      padding: EdgeInsets.only(
        left: widget.paddingLeft ?? 0,
        right: widget.paddingRight ?? 0,
        top: widget.paddingTop ?? 0,
        bottom: widget.paddingBottom ?? 0,
      ),
      child: DottedBorder(
        color: widget.dottedBorderColor ?? Colors.grey,
        strokeWidth: widget.dottedBorderWeight ?? 1,
        dashPattern: const [6, 3],
        borderType: BorderType.RRect,
        radius: Radius.circular(widget.containerRadius ?? 8),
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: widget.backgroundColor ?? Colors.transparent,
            borderRadius: BorderRadius.circular(widget.containerRadius ?? 8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  left: widget.imageLogoPaddingLeft ?? 0,
                  right: widget.imageLogoPaddingRight ?? 0,
                  top: widget.imageLogoPaddingTop ?? 0,
                  bottom: widget.imageLogoPaddingBottom ?? 0,
                ),
                child: widget.imageLogo != null && widget.imageLogo!.isNotEmpty
                    ? Image.network(widget.imageLogo!, fit: BoxFit.contain)
                    : const SizedBox(),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: widget.textLogoURLPaddingLeft ?? 0,
                    right: widget.textLogoURLPaddingRight ?? 0,
                    top: widget.textLogoURLPaddingTop ?? 0,
                    bottom: widget.textLogoURLPaddingBottom ?? 0,
                  ),
                  child: Text(
                    widget.textLogoURL ?? '',
                    textAlign: widget.positionTextLogoURL == 'left'
                        ? TextAlign.left
                        : widget.positionTextLogoURL == 'right'
                            ? TextAlign.right
                            : TextAlign.center,
                    style: TextStyle(
                      color: widget.textLogoURLColor ?? Colors.black,
                      fontSize: widget.textLogoURLSize ?? 14,
                      fontWeight: FontWeight.values.firstWhere(
                        (e) => e.toString() == 'FontWeight.' + (widget.fontWeightTextLogoURL ?? 'w400'),
                        orElse: () => FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  if (widget.iconLeft != null)
                    Padding(
                      padding: EdgeInsets.only(
                        left: widget.leftIconPaddingLeft ?? 0,
                        right: widget.leftIconPaddingRight ?? 0,
                        top: widget.leftIconPaddingTop ?? 0,
                        bottom: widget.leftIconPaddingBottom ?? 0,
                      ),
                      child: widget.iconLeft!,
                    ),
                  if (widget.iconRight != null)
                    Padding(
                      padding: EdgeInsets.only(
                        left: widget.rightIconPaddingLeft ?? 0,
                        right: widget.rightIconPaddingRight ?? 0,
                        top: widget.rightIconPaddingTop ?? 0,
                        bottom: widget.rightIconPaddingBottom ?? 0,
                      ),
                      child: widget.iconRight!,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
