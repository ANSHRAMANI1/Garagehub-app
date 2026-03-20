import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:garage_hub/UI/commons/text_widgets/base/custom_base_text_widget.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';

class SkipTextButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String? text;
  final Color? textColor;

  const SkipTextButton({
    super.key,
    required this.onPressed,
    this.text,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topRight,
      child: TextButton(
        onPressed: onPressed,
        child: CustomBaseTextWidget(
          title: text ?? AppConstants.skipText.tr,
          fontSize: 16,
          fontFamily: FontConstant.archivoBold,
          titleColor: textColor ?? ColorConstants.white,
        ),
      ),
    );
  }
}
