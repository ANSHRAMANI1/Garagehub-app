import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:get/get.dart';

class ReceptionistSectionHeader extends StatelessWidget {
  const ReceptionistSectionHeader({
    super.key,
    required this.title,
    this.onSeeAllTap,
  });

  final String title;
  final VoidCallback? onSeeAllTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              color: ColorConstants.black,
              fontFamily: FontConstant.archivoBold,
              fontWeight: FontWeight.w700,
            ),
          ),
          GestureDetector(
            onTap: onSeeAllTap,
            child: _buildSeeAllButton(),
          ),
        ],
      ),
    );
  }

  Widget _buildSeeAllButton() {
    final double buttonHeight = screenHeight * 0.035;
    final double circleSize = buttonHeight;
    final double horizontalPadding = screenWidth * 0.025;
    final double overlap = circleSize * 0.15;
    final BorderRadius pillRadius = BorderRadius.circular(buttonHeight / 2);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: buttonHeight,
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          decoration: BoxDecoration(
            color: ColorConstants.primaryBtnColor,
            borderRadius: pillRadius,
            boxShadow: [
              BoxShadow(
                color: ColorConstants.blackWithAlpha15,
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            AppConstants.seeAll.tr,
            style: TextStyle(
              fontSize: 14,
              color: ColorConstants.white,
              fontFamily: FontConstant.archivoMedium,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Transform.translate(
          offset: Offset(-overlap, 0),
          child: Container(
            width: circleSize,
            height: circleSize,
            decoration: BoxDecoration(
              color: ColorConstants.primaryBtnColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: ColorConstants.blackWithAlpha15,
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.arrow_forward_ios_rounded,
              size: screenHeight * 0.017,
              color: ColorConstants.white,
            ),
          ),
        ),
      ],
    );
  }
}
