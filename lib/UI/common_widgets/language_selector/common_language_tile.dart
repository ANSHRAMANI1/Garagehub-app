import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class CommonLanguageTile extends StatelessWidget {
  const CommonLanguageTile({
    super.key,
    required this.flag,
    required this.name,
    required this.isSelected,
    required this.onTap,
  });

  final String flag;
  final String name;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: screenHeight * 0.06,
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: ColorConstants.greyE8,
            width: 1,
          ),
        ),
        child: Row(
          children: <Widget>[
            Text(
              flag,
              style: const TextStyle(fontSize: 28),
            ),
            SizedBox(width: screenWidth * 0.03),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: ColorConstants.black,
                  fontFamily: FontConstant.archivoMedium,
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 15,
              height: 15,
              decoration: BoxDecoration(
                color:
                    isSelected ? ColorConstants.primaryBtnColor : ColorConstants.white,
                border: Border.all(
                  color: isSelected
                      ? ColorConstants.primaryBtnColor
                      : ColorConstants.greyBB,
                  width: 1.8,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: isSelected
                  ? Icon(
                      Icons.check,
                      size: 12,
                      color: ColorConstants.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
