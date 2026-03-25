import 'package:flutter/material.dart';
import 'package:garage_hub/UI/common_widgets/common_icon_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class CommonBackButton extends StatelessWidget {
  const CommonBackButton({
    super.key,
    this.onTap,
    this.size,
    this.iconSize,
    this.backgroundColor,
    this.iconColor,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
  });

  final VoidCallback? onTap;
  final double? size;
  final double? iconSize;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final double? borderWidth;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final double shortestSide = screenWidth < screenHeight
        ? screenWidth
        : screenHeight;
    final double resolvedSize = size ?? (shortestSide * 0.11);
    final double resolvedIconSize = iconSize ?? (resolvedSize * 0.46);

    return CommonIconButton(
      onTap: onTap,
      size: resolvedSize,
      iconSize: resolvedIconSize,
      backgroundColor: backgroundColor ?? ColorConstants.white,
      iconColor: iconColor ?? ColorConstants.black,
      borderColor: borderColor ?? const Color(0xFFDDEAFE),
      borderWidth: borderWidth ?? 1,
      borderRadius: borderRadius ?? (resolvedSize * 0.32),
      icon: Icons.arrow_back_ios_new_rounded,
    );
  }
}
