import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/models/language_option.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class CommonLanguageSelectedCard extends StatelessWidget {
  const CommonLanguageSelectedCard({super.key, required this.option});

  final LanguageOption option;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: screenHeight * 0.07,
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorConstants.greyE8, width: 1.2),
      ),
      child: Row(
        children: <Widget>[
          Text(option.flag, style: const TextStyle(fontSize: 28)),
          SizedBox(width: screenWidth * 0.03),
          Expanded(
            child: Text(
              option.label,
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
              color: ColorConstants.primaryBtnColor,
              border: Border.all(color: ColorConstants.primaryBtnColor),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Icon(Icons.check, size: 12, color: ColorConstants.white),
          ),
        ],
      ),
    );
  }
}
