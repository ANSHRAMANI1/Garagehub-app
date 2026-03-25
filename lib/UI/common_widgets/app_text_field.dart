import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// COMMON APP TEXT FIELD
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
///
/// A unified TextField used across the entire app.
/// - Border style from ResetPassword screen (grey enabled, grey888 focused)
/// - Suffix icon behaviour from Login screen (IconButton widget)
/// - Matches the height/padding conventions used everywhere
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.obscureText = false,
    this.suffixIcon,
    this.prefixIcon,
    this.prefixText,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.done,
    this.focusNode,
    this.inputFormatters,
    this.onChanged,
    this.onTapOutside,
    this.height,
    this.fontSize,
    this.hintFontSize,
    this.contentPadding,
    this.readOnly = false,
    this.onTap,
    this.maxLines = 1,
    this.minLines,
  });

  final TextEditingController controller;
  final String hintText;
  final bool obscureText;

  /// Pass an [IconButton] for password visibility toggles,
  /// or any other widget you need as a suffix.
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final String? prefixText;

  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final TapRegionCallback? onTapOutside;
  final double? height;
  final double? fontSize;
  final double? hintFontSize;
  final EdgeInsetsGeometry? contentPadding;
  final bool readOnly;
  final VoidCallback? onTap;
  final int maxLines;
  final int? minLines;

  @override
  Widget build(BuildContext context) {
    final bool isMultiLine = maxLines > 1;
    final double resolvedHeight =
        height ?? (isMultiLine ? screenHeight * 0.12 : screenHeight * 0.065);
    final double resolvedFontSize = fontSize ?? 14.5;
    final double resolvedHintFontSize = hintFontSize ?? resolvedFontSize;
    final EdgeInsetsGeometry resolvedPadding = contentPadding ??
        EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04,
          vertical:
              isMultiLine ? screenHeight * 0.016 : screenHeight * 0.018,
        );

    return SizedBox(
      height: resolvedHeight,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        obscureText: obscureText,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        inputFormatters: inputFormatters,
        onChanged: onChanged,
        onTapOutside: onTapOutside,
        readOnly: readOnly,
        onTap: onTap,
        maxLines: maxLines,
        minLines: minLines,
        style: TextStyle(
          fontSize: resolvedFontSize,
          color: ColorConstants.black,
          fontFamily: FontConstant.archivoRegular,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            fontSize: resolvedHintFontSize,
            color: ColorConstants.greyBB,
            fontFamily: FontConstant.archivoRegular,
            fontWeight: FontWeight.w400,
          ),
          filled: true,
          fillColor: ColorConstants.white,
          prefixIcon: prefixIcon,
          prefixText: prefixText,
          prefixStyle: TextStyle(
            fontSize: resolvedFontSize,
            color: ColorConstants.grey888,
            fontFamily: FontConstant.archivoRegular,
          ),
          suffixIcon: suffixIcon,
          contentPadding: resolvedPadding,
          // ── Borders (reset password style) ──
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: ColorConstants.primaryBtnBorderColor,
              width: 1,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: ColorConstants.primaryBtnBorderColor,
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: ColorConstants.textFieldSelectedBorderColor,
              width: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
