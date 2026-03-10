import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';

class CustomBaseTextWidget extends StatelessWidget {
  const CustomBaseTextWidget({
    super.key,
    this.title,
    this.titleColor,
    this.titleTextAlign = TextAlign.left,
    this.maxLine,
    this.fontWeight,
    this.textOverflow,
    this.fontSize,
    this.height,
    this.foreground,
    this.fontFamily,
    this.underline = false,
    this.letterSpacing,
    this.underlineColor,
  });

  final String? title;
  final Color? titleColor;
  final TextAlign? titleTextAlign;
  final int? maxLine;
  final FontWeight? fontWeight;
  final TextOverflow? textOverflow;
  final double? fontSize;
  final double? height;
  final Paint? foreground;
  final String? fontFamily;
  final bool underline;
  final double? letterSpacing;
  final Color? underlineColor;

  @override
  Widget build(BuildContext context) {
    return Text(
      title ?? '',
      style: TextStyle(
        color: foreground != null
            ? null
            : (titleColor ?? ColorConstants.primaryTextColor),
        fontSize: fontSize,
        height: height ?? 1.2,
        fontFamily: fontFamily ?? FontConstant.archivoMedium,
        foreground: foreground,
        fontWeight: fontWeight ?? FontWeight.normal,
        decorationColor: underlineColor ?? Colors.blue,
        decoration: underline ? TextDecoration.underline : null,
        letterSpacing: letterSpacing,
      ),
      textAlign: titleTextAlign,
      maxLines: maxLine,
      overflow: textOverflow,
      softWrap: true,
    );
  }
}

class CustomBaseErrorTextWidget extends StatelessWidget {
  const CustomBaseErrorTextWidget({super.key, this.title});

  final String? title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title ?? '',
      style: TextStyle(
        color: Color(0XFFEF4444),
        fontSize: 12,
        fontFamily: FontConstant.archivoRegular,
      ),
    );
  }
}
