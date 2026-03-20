import 'package:flutter/material.dart';
import 'package:garage_hub/UI/commons/text_widgets/base/custom_base_text_widget.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class OutlinedActionButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final Widget? child;
  final Widget? icon;
  final double? height;
  final double? width;
  final double borderRadius;
  final double borderWidth;
  final EdgeInsetsGeometry? padding;
  final bool isDisabled;
  final Color? borderColor;
  final Color? disabledBorderColor;
  final Color? textColor;
  final Color? disabledTextColor;

  const OutlinedActionButton({
    super.key,
    required this.onPressed,
    this.text = '',
    this.child,
    this.icon,
    this.height,
    this.width,
    this.borderRadius = 12,
    this.borderWidth = 1,
    this.padding,
    this.isDisabled = false,
    this.borderColor,
    this.disabledBorderColor,
    this.textColor,
    this.disabledTextColor,
  });

  @override
  Widget build(BuildContext context) {
    final bool useDefaultHeight = height == null && padding == null;
    final double? resolvedHeight =
        useDefaultHeight ? screenHeight * 0.06 : height;
    final Color resolvedBorderColor = isDisabled
        ? (disabledBorderColor ??
            (borderColor ?? ColorConstants.primaryBtnColor)
                .withValues(alpha: 0.7))
        : (borderColor ?? ColorConstants.primaryBtnColor);
    final Color resolvedTextColor = isDisabled
        ? (disabledTextColor ??
            (textColor ?? ColorConstants.primaryBtnColor)
                .withValues(alpha: 0.7))
        : (textColor ?? ColorConstants.primaryBtnColor);

    final Widget content = child ??
        (icon != null
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon!,
                  SizedBox(width: 8),
                  CustomBaseTextWidget(
                    title: text,
                    fontSize: 16,
                    fontFamily: FontConstant.archivoBold,
                    titleColor: resolvedTextColor,
                  ),
                ],
              )
            : CustomBaseTextWidget(
                title: text,
                fontSize: 16,
                fontFamily: FontConstant.archivoBold,
                titleColor: resolvedTextColor,
              ));

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(borderRadius),
      child: InkWell(
        onTap: isDisabled ? null : onPressed,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Container(
          height: resolvedHeight,
          width: width,
          constraints:
              useDefaultHeight ? const BoxConstraints(maxHeight: 60) : null,
          padding: padding,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: resolvedBorderColor,
              width: borderWidth,
            ),
          ),
          child: content,
        ),
      ),
    );
  }
}
