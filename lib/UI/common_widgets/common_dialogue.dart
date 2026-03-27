import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/outlined_action_button.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/image_constants.dart';
import '../../../infrastructure/commons/screen_utils.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// LOGOUT CONFIRMATION DIALOG
///
/// Usage:
///   showLogoutDialog(
///     onNextCallback: () { /* handle logout */ },
///     onCancelCallback: () { /* handle cancel */ },
///   );
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
void showLogoutDialog({
  required VoidCallback onNextCallback,
  VoidCallback? onCancelCallback,
}) {
  Get.dialog(
    Dialog(
      backgroundColor: ColorConstants.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      insetPadding: EdgeInsets.symmetric(horizontal: screenWidth * 0.06),
      child: _LogoutDialogContent(
        onNextCallback: onNextCallback,
        onCancelCallback: onCancelCallback,
      ),
    ),
    barrierDismissible: false,
    barrierColor: Colors.black.withOpacity(0.35),
  );
}

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// DIALOG CONTENT WIDGET (private)
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class _LogoutDialogContent extends StatelessWidget {
  final VoidCallback onNextCallback;
  final VoidCallback? onCancelCallback;

  const _LogoutDialogContent({
    required this.onNextCallback,
    this.onCancelCallback,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        screenWidth * 0.06,
        screenHeight * 0.025,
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
              onTap: () {
                Get.back();
                onCancelCallback?.call();
              },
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

          // ── Logout Icon ──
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
            AppConstants.logoutDescText.tr,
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
                  onPressed: () {
                    Get.back();
                    onCancelCallback?.call();
                  },
                  height: screenHeight * 0.058,
                  borderRadius: 14,
                  borderWidth: 1,
                  borderColor: ColorConstants.primaryBtnColor,
                  textColor: ColorConstants.authLinkTextColor,
                  text: AppConstants.cancelText.tr,
                ),
              ),
              SizedBox(width: screenWidth * 0.04),

              // Logout Button
              Expanded(
                child: PrimaryActionButton(
                  onPressed: () {
                    Get.back();
                    onNextCallback();
                  },
                  height: screenHeight * 0.058,
                  borderRadius: 14,
                  text: AppConstants.logoutText.tr,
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
