import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'forgot_password_controller.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// FORGOT PASSWORD SCREEN
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class ForgotPasswordScreen extends GetView<ForgotPasswordController> {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ForgotPasswordController>(
      init: ForgotPasswordController(),
      builder: (ForgotPasswordController controller) {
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
                onTap: controller.onBackToLogin,
                size: screenHeight * 0.04,
                iconSize: screenHeight * 0.022,
              ),
            ),
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.06),
              child: Form(
                key: controller.formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: screenHeight * 0.06),

                    // ── Title ──
                    Center(
                      child: Text(
                        AppConstants.forgotPasswordTitle.tr,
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

                    // ── Description ──
                    Center(
                      child: Text(
                        AppConstants.forgotPasswordDesc.tr,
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

                    // ── Email ID Label ──
                    buildLabel(AppConstants.emailIdLabel.tr),
                    SizedBox(height: screenHeight * 0.008),

                    // ── Email TextField ──
                    AppTextField(
                      controller: controller.emailController,
                      hintText: AppConstants.enterEmailIdHint.tr,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                    ),
                    SizedBox(height: screenHeight * 0.04),

                    // ── Send Button ──
                    controller.isLoading
                        ? PrimaryActionButton(
                            onPressed: () {},
                            child: const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            ),
                          )
                        : PrimaryActionButton(
                            onPressed: controller.onSendPressed,
                            text: AppConstants.sendText.tr,
                          ),
                    SizedBox(height: screenHeight * 0.04),

                    // ── Back to Login ──
                    Center(
                      child: GestureDetector(
                        onTap: controller.onBackToLogin,
                        child: Text(
                          AppConstants.backToLoginText.tr,
                          style: TextStyle(
                            fontSize: 14,
                            color: ColorConstants.black,
                            fontFamily: FontConstant.archivoMedium,
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.04),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Helpers ──

  Widget buildLabel(String text) {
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
