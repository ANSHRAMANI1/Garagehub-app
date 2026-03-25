import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class InventoryManagerHeaderAction extends StatelessWidget {
  const InventoryManagerHeaderAction({
    super.key,
    required this.icon,
    this.onTap,
    this.filled = false,
    this.hasIndicator = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;
  final bool hasIndicator;

  @override
  Widget build(BuildContext context) {
    final Widget button = Container(
      width: screenWidth * 0.1,
      height: screenWidth * 0.1,
      decoration: BoxDecoration(
        color: filled ? ColorConstants.greyF5 : ColorConstants.white,
        shape: BoxShape.circle,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ColorConstants.blackWithAlpha06,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        icon,
        color: ColorConstants.black,
        size: screenHeight * 0.026,
      ),
    );

    return GestureDetector(
      onTap: onTap,
      child: hasIndicator
          ? Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                button,
                Positioned(
                  right: screenWidth * 0.028,
                  top: screenWidth * 0.022,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: ColorConstants.black,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            )
          : button,
    );
  }
}
