import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class ReceptionistNavItem {
  final IconData icon;
  final String labelKey;

  const ReceptionistNavItem({
    required this.icon,
    required this.labelKey,
  });
}

class ReceptionistBottomNavBar extends StatelessWidget {
  const ReceptionistBottomNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onTap,
    required this.barWidth,
    required this.barHeight,
  });

  final List<ReceptionistNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final double barWidth;
  final double barHeight;

  @override
  Widget build(BuildContext context) {
    final double selectedItemBackgroundHeight = barHeight * 0.68;
    final double selectedItemHorizontalPadding = barHeight * 0.2;
    final double selectedItemVerticalPadding = barHeight * 0.035;

    return Container(
      width: barWidth,
      height: barHeight,
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.02),
      decoration: BoxDecoration(
        color: ColorConstants.primaryBtnColor,
        borderRadius: BorderRadius.circular(50),
        boxShadow: [
          BoxShadow(
            color: ColorConstants.blackWithAlpha20,
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List<Widget>.generate(items.length, (int index) {
          final ReceptionistNavItem item = items[index];
          final bool isActive = index == selectedIndex;
          return GestureDetector(
            onTap: () => onTap(index),
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              height: double.infinity,
              child: Center(
                child: AnimatedContainer(
                    width: screenWidth * 0.16,
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    height: selectedItemBackgroundHeight,
                    padding: EdgeInsets.symmetric(
                      horizontal: selectedItemHorizontalPadding,
                      vertical: selectedItemVerticalPadding,
                    ),
                  decoration: BoxDecoration(
                    color:
                        isActive ? ColorConstants.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: ColorConstants.blackWithAlpha08,
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isActive
                              ? ColorConstants.primaryBtnColor
                              : ColorConstants.whiteWithAlpha12,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 3,
                            vertical: 2,
                          ),
                          child: Icon(
                            item.icon,
                            color: isActive
                                ? ColorConstants.white
                                : ColorConstants.white,
                            size: barHeight * 0.22,
                          ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.0015),
                      Text(
                        item.labelKey.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: isActive
                              ? ColorConstants.primaryBtnColor
                              : ColorConstants.white,
                          fontFamily: FontConstant.archivoMedium,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
