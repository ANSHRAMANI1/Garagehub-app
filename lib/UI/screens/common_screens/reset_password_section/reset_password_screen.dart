import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import '../../../../infrastructure/commons/screen_utils.dart';
import 'reset_password_controller.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// RESET PASSWORD SCREEN
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class ResetPasswordScreen extends GetView<ResetPasswordController> {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ResetPasswordController>(
      init: ResetPasswordController(),
      builder: (ResetPasswordController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: AppBar(
            backgroundColor: ColorConstants.backgroundColor,
            elevation: 2,
            shadowColor: ColorConstants.blackWithAlpha08,
            scrolledUnderElevation: 2,
            leading: Padding(
              padding: EdgeInsets.only(left: screenWidth * 0.02),
              child: CommonBackButton(
                onTap: controller.onBack,
                size: screenHeight * 0.04,
                iconSize: screenHeight * 0.022,
              ),
            ),
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.06),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: screenHeight * 0.06),

                  // ── Title ──
                  Center(
                    child: Text(
                      AppConstants.changePasswordTitleText.tr,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: ColorConstants.black,
                        fontFamily: FontConstant.archivoBold,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.012),

                  // ── Subtitle ──
                  Center(
                    child: Text(
                      AppConstants.changePasswordDescText.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: ColorConstants.grey888,
                        fontFamily: FontConstant.archivoRegular,
                        fontWeight: FontWeight.w400,
                        height: 1.4,
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.06),

                  // ── New Password Field ──
                  _buildLabel(AppConstants.createNewPassHintText.tr),
                  SizedBox(height: screenHeight * 0.008),
                  AppTextField(
                    controller: controller.newPasswordController,
                    hintText: AppConstants.enterNewPasswordHintText.tr,
                    obscureText: controller.isNewPasswordVisible,
                    focusNode: controller.newPasswordFocusNode,
                    suffixIcon: IconButton(
                      icon: Icon(
                        controller.isNewPasswordVisible
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: ColorConstants.greyBB,
                        size: screenHeight * 0.025,
                      ),
                      onPressed: controller.toggleNewPasswordVisibility,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),

                  // ── Confirm Password Field ──
                  _buildLabel(AppConstants.confirmNewPassHintText.tr),
                  SizedBox(height: screenHeight * 0.008),
                  AppTextField(
                    controller: controller.confirmPasswordController,
                    hintText: AppConstants.enterPasswordAgainHintText.tr,
                    obscureText: controller.isConfirmPasswordVisible,
                    focusNode: controller.confirmPasswordFocusNode,
                    suffixIcon: IconButton(
                      icon: Icon(
                        controller.isConfirmPasswordVisible
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: ColorConstants.greyBB,
                        size: screenHeight * 0.025,
                      ),
                      onPressed: controller.toggleConfirmPasswordVisibility,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.04),

                  // ── Continue Button ──
                  PrimaryActionButton(
                    onPressed: controller.onResetPassword,
                    text: AppConstants.changePasswordText.tr,
                  ),
                  SizedBox(height: screenHeight * 0.04),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Helpers ──

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: ColorConstants.black,
        fontFamily: FontConstant.archivoMedium,
        letterSpacing: 0.1,
      ),
    );
  }
}
