
import 'package:flutter/material.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

import '../neho_app_theme.dart';

class NehoAnimatedSwitch extends StatelessWidget {
  final RxBool value; // reactive bool
  final double width;
  final double height;
  final Color? activeColor;
  final Color? inactiveColor;
  final Color? knobColor;

  const NehoAnimatedSwitch({
    super.key,
    required this.value,
    this.width = 42,
    this.height = 24,
    this.activeColor,
    this.inactiveColor,
    this.knobColor,
  });

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<MyCustomColors>()!;

    return Obx(() {
      return GestureDetector(
        onTap: () => value.value = !value.value,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          width: width,
          height: height,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: value.value
                ? (activeColor ?? customColors.greenColor!)
                : (inactiveColor ?? customColors.customTextFieldFilledColor!),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment:
            value.value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: height - 4,
              height: height - 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: knobColor ?? customColors.toggleColor!,
              ),
            ),
          ),
        ),
      );
    });
  }
}