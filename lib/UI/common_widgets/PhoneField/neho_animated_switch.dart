import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';

class NehoAnimatedSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final double width;
  final double height;
  final Color? activeColor;
  final Color? inactiveColor;
  final Color? knobColor;

  const NehoAnimatedSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.width = 42,
    this.height = 24,
    this.activeColor,
    this.inactiveColor,
    this.knobColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        width: width,
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: value
              ? (activeColor ?? ColorConstants.greenSuccess)
              : (inactiveColor ?? ColorConstants.textFieldFillColor),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: height - 4,
            height: height - 4,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: knobColor ?? ColorConstants.white,
            ),
          ),
        ),
      ),
    );
  }
}
