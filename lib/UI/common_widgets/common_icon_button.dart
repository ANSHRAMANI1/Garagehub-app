import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';

class CommonIconButton extends StatelessWidget {
  const CommonIconButton({
    super.key,
    this.onTap,
    this.icon,
    this.child,
    this.size = 48,
    this.iconSize = 22,
    this.backgroundColor = ColorConstants.white,
    this.iconColor = Colors.black,
    this.borderColor = const Color(0xFFDDEAFE),
    this.borderWidth = 1,
    this.borderRadius = 20,
    this.padding,
  }) : assert(icon != null || child != null, 'Provide either icon or child.');

  final VoidCallback? onTap;
  final IconData? icon;
  final Widget? child;
  final double size;
  final double iconSize;
  final Color backgroundColor;
  final Color iconColor;
  final Color borderColor;
  final double borderWidth;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final Widget content =
        child ??
        Icon(
          icon,
          size: iconSize,
          color: iconColor,
        );

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(borderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: SizedBox.square(
          dimension: size,
          child: Ink(
            padding: padding,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: borderColor,
                width: borderWidth,
              ),
            ),
            child: Center(child: content),
          ),
        ),
      ),
    );
  }
}
