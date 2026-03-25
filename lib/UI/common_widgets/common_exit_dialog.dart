import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/outlined_action_button.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/image_constants.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

/// Shows a confirmation dialog before exiting the app.
///
/// Usage:
/// ```dart
/// PopScope(
///   canPop: false,
///   onPopInvoked: (didPop) {
///     if (!didPop) showExitConfirmationDialog();
///   },
///   child: ...
/// )
/// ```
void showExitConfirmationDialog() {
  if (Get.isDialogOpen == true) {
    return;
  }

  Get.dialog(
    Dialog(
      backgroundColor: ColorConstants.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      insetPadding: EdgeInsets.symmetric(horizontal: screenWidth * 0.06),
      child: const _ExitDialogContent(),
    ),
    barrierDismissible: false,
    barrierColor: Colors.black.withOpacity(0.35),
  );
}

class _ExitDialogContent extends StatelessWidget {
  const _ExitDialogContent();

  void _handleExit() {
    Get.back();
    if (Platform.isAndroid) {
      SystemNavigator.pop();
    } else if (Platform.isIOS) {
      exit(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        screenWidth * 0.06,
        screenHeight * 0.024,
        screenWidth * 0.06,
        screenHeight * 0.028,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Close Button ──
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: Get.back,
              child: Container(
                width: screenWidth * 0.08,
                height: screenWidth * 0.08,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: ColorConstants.primaryBtnColor,
                    width: 1,
                  ),
                ),
                child: Icon(
                  Icons.close,
                  size: screenHeight * 0.02,
                  color: ColorConstants.authLinkTextColor,
                ),
              ),
            ),
          ),
          SizedBox(height: screenHeight * 0.018),

          // ── Exit Icon ──
          Image.asset(
            ImageConstants.logoutPngIcon,
            height: screenHeight * 0.07,
            width: screenHeight * 0.07,
          ),
          SizedBox(height: screenHeight * 0.022),

          // ── Title ──
          Text(
            AppConstants.areYouSureText.tr,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              color: ColorConstants.black,
              fontFamily: FontConstant.archivoBold,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: screenHeight * 0.01),

          // ── Subtitle ──
          Text(
            AppConstants.exitDescText.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              color: ColorConstants.grey888,
              fontFamily: FontConstant.archivoRegular,
              fontWeight: FontWeight.w400,
              height: 1.5,
            ),
          ),
          SizedBox(height: screenHeight * 0.03),

          // ── Action Buttons ──
          Row(
            children: [
              // Cancel Button
              Expanded(
                child: OutlinedActionButton(
                  onPressed: Get.back,
                  height: screenHeight * 0.058,
                  borderRadius: 14,
                  borderWidth: 1,
                  borderColor: ColorConstants.primaryBtnColor,
                  textColor: ColorConstants.authLinkTextColor,
                  text: AppConstants.cancelText.tr,
                ),
              ),
              SizedBox(width: screenWidth * 0.04),

              // Exit Button
              Expanded(
                child: PrimaryActionButton(
                  onPressed: _handleExit,
                  height: screenHeight * 0.058,
                  borderRadius: 14,
                  text: AppConstants.exitText.tr,
                  backgroundColor: ColorConstants.primaryBtnColor,
                  textColor: ColorConstants.white,
                  textSize: 15,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
