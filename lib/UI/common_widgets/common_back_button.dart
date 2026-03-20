import 'package:flutter/material.dart';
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
  });

  final VoidCallback? onTap;
  final double? size;
  final double? iconSize;
  final Color? backgroundColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final double resolvedSize = size ?? (screenWidth * 0.09);
    final double resolvedIconSize = iconSize ?? (screenHeight * 0.03);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: resolvedSize,
        height: resolvedSize,
        decoration: BoxDecoration(
          color: backgroundColor ?? ColorConstants.greyE8,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.chevron_left,
          color: iconColor ?? ColorConstants.black,
          size: resolvedIconSize,
        ),
      ),
    );
  }
}
