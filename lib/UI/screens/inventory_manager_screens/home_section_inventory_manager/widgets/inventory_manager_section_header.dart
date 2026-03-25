import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class InventoryManagerSectionHeader extends StatelessWidget {
  const InventoryManagerSectionHeader({
    super.key,
    required this.title,
    this.onSeeAllTap,
  });

  final String title;
  final VoidCallback? onSeeAllTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: ColorConstants.black,
              fontFamily: FontConstant.archivoBold,
            ),
          ),
        ),
        GestureDetector(
          onTap: onSeeAllTap,
          child: Row(
            children: <Widget>[
              Text(
                'See all',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: ColorConstants.black,
                  fontFamily: FontConstant.archivoMedium,
                ),
              ),
              SizedBox(width: screenWidth * 0.004),
              Icon(
                Icons.chevron_right_rounded,
                size: screenHeight * 0.022,
                color: ColorConstants.black,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
