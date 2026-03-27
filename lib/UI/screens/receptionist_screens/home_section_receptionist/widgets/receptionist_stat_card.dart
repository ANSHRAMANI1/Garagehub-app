import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class ReceptionistStatCard extends StatelessWidget {
  const ReceptionistStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.leadingIcon,
    required this.trailingIcon,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData leadingIcon;
  final IconData trailingIcon;

  @override
  Widget build(BuildContext context) {
    final double iconBoxSize = screenHeight * 0.036;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.04,
        vertical: screenHeight * 0.017,
      ),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: ColorConstants.blackWithAlpha08,
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: ColorConstants.primaryBtnLightColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: iconBoxSize,
                    height: iconBoxSize,
                    decoration: BoxDecoration(
                      color: ColorConstants.primaryBtnLightColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: ColorConstants.primaryBtnMediumLightColor,
                      ),
                    ),
                    child: Icon(
                      leadingIcon,
                      color: ColorConstants.primaryBtnColor,
                      size: screenHeight * 0.022,
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      color: ColorConstants.primaryBtnColor,
                      fontFamily: FontConstant.archivoRegular,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Icon(
                trailingIcon,
                color: ColorConstants.primaryBtnColor,
                size: screenHeight * 0.02,
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.012),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 26,
                  color: ColorConstants.black,
                  fontFamily: FontConstant.archivoBold,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: screenWidth * 0.012),
              Padding(
                padding: EdgeInsets.only(bottom: screenHeight * 0.004),
                child: Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: ColorConstants.grey7F,
                    fontFamily: FontConstant.archivoRegular,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
