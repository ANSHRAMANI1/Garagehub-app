import 'package:flutter/material.dart';
import 'package:garage_hub/UI/commons/text_widgets/base/custom_base_text_widget.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class PrimaryActionButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final Widget? child;
  final Widget? icon;
  final double? height;
  final double? width;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool isDisabled;
  final bool isLoading;
  final Widget? loadingWidget;
  final Color? backgroundColor;
  final Color? disabledBackgroundColor;
  final Color? borderColor;
  final double borderWidth;
  final Color? textColor;
  final double textSize;

  const PrimaryActionButton({
    super.key,
    required this.onPressed,
    this.text = '',
    this.child,
    this.icon,
    this.height,
    this.width,
    this.borderRadius = 14,
    this.padding,
    this.isDisabled = false,
    this.isLoading = false,
    this.loadingWidget,
    this.backgroundColor,
    this.disabledBackgroundColor,
    this.borderColor,
    this.borderWidth = 1,
    this.textColor,
    this.textSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    final bool shouldDisable = isDisabled || isLoading;
    final Color baseColor =
        backgroundColor ?? ColorConstants.primaryBtnColor;
    final Color resolvedColor = shouldDisable
        ? (disabledBackgroundColor ?? baseColor.withValues(alpha: 0.7))
        : baseColor;
    final bool isWhiteBg = resolvedColor == ColorConstants.white;
    final Color resolvedTextColor = textColor ??
        (isWhiteBg ? ColorConstants.black : ColorConstants.primaryBtnTextColor);
    final BorderSide resolvedBorderSide = borderColor != null
        ? BorderSide(color: borderColor!, width: borderWidth)
        : (isWhiteBg
            ? const BorderSide(color: ColorConstants.greyE0, width: 1)
            : BorderSide.none);
    final bool useDefaultHeight = height == null && padding == null;
    final double? resolvedHeight =
        useDefaultHeight ? screenHeight * 0.06 : height;

    final Widget content = isLoading
        ? (loadingWidget ??
            child ??
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: ColorConstants.primaryBtnTextColor,
              ),
            ))
        : (child ??
            (icon != null
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      icon!,
                      SizedBox(width: 8),
                      CustomBaseTextWidget(
                        title: text,
                        fontSize: textSize,
                        fontFamily: FontConstant.archivoBold,
                        titleColor: resolvedTextColor,
                      ),
                    ],
                  )
                : CustomBaseTextWidget(
                    title: text,
                    fontSize: textSize,
                    fontFamily: FontConstant.archivoBold,
                    titleColor: resolvedTextColor,
                  )));

    return Material(
      color: resolvedColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: resolvedBorderSide,
      ),
      child: InkWell(
        onTap: shouldDisable ? null : onPressed,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Container(
          height: resolvedHeight,
          width: width,
          constraints:
              useDefaultHeight ? const BoxConstraints(maxHeight: 60) : null,
          padding: padding,
          alignment: Alignment.center,
          child: content,
        ),
      ),
    );
  }
}
