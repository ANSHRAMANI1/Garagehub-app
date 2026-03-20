import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/UI/common_widgets/outlined_action_button.dart';

class CustomerActionBar extends StatelessWidget {
  const CustomerActionBar({
    super.key,
    required this.onApprove,
    required this.onDecline,
  });

  final VoidCallback onApprove;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedActionButton(
            onPressed: onDecline,
            borderRadius: 12,
            borderWidth: 1.2,
            padding: EdgeInsets.symmetric(vertical: h * 0.016),
            borderColor: ColorConstants.black,
            textColor: ColorConstants.black,
            text: AppConstants.declineText.tr,
          ),
        ),
        SizedBox(width: w * 0.04),
        Expanded(
          child: PrimaryActionButton(
            onPressed: onApprove,
            borderRadius: 12,
            padding: EdgeInsets.symmetric(vertical: h * 0.016),
            text: AppConstants.approveText.tr,
            backgroundColor: ColorConstants.black,
            textColor: ColorConstants.white,
            textSize: 13.5,
          ),
        ),
      ],
    );
  }
}
