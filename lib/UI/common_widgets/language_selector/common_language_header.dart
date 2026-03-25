import 'package:flutter/material.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/UI/common_widgets/common_icon_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class CommonLanguageHeader extends StatelessWidget {
  const CommonLanguageHeader({
    super.key,
    required this.title,
    this.onBack,
    this.trailingIcon,
    this.onTrailingTap,
  });

  final String title;
  final VoidCallback? onBack;
  final IconData? trailingIcon;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.05,
        vertical: screenHeight * 0.01,
      ),
      child: Row(
        children: <Widget>[
          CommonBackButton(
            onTap: onBack,
            size: screenHeight * 0.04,
            iconSize: 15,
            backgroundColor: ColorConstants.sectionBgGrey,
            iconColor: ColorConstants.blackIcon,
          ),
          SizedBox(width: screenWidth * 0.03),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: ColorConstants.black,
                fontFamily: FontConstant.archivoBold,
              ),
            ),
          ),
          if (trailingIcon != null)
            CommonIconButton(
              onTap: onTrailingTap,
              size: screenHeight * 0.04,
              iconSize: 18,
              backgroundColor: ColorConstants.sectionBgGrey,
              borderColor: ColorConstants.sectionBgGrey,
              borderRadius: screenHeight * 0.012,
              icon: trailingIcon,
              iconColor: ColorConstants.blackIcon,
            ),
        ],
      ),
    );
  }
}
