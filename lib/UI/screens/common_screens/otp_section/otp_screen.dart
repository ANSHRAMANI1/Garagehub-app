import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import '../../../../infrastructure/commons/screen_utils.dart';
import 'otp_controller.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// OTP VERIFICATION SCREEN
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class OtpScreen extends GetView<OtpController> {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OtpController>(
      init: OtpController(),
      builder: (OtpController controller) {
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
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.06),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: screenHeight * 0.08),

                  // ── Title ──
                  Text(
                    AppConstants.verifyEmailText.tr,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                      color: ColorConstants.black,
                      fontFamily: FontConstant.archivoBold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),

                  // ── Subtitle ──
                  Text(
                    AppConstants.otpSentDescText.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: ColorConstants.grey888,
                      fontFamily: FontConstant.archivoRegular,
                      fontWeight: FontWeight.w400,
                      height: 1.5,
                    ),
                  ),
                  Text(
                    controller.email,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: ColorConstants.grey888,
                      fontFamily: FontConstant.archivoRegular,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.05),

                  // ── OTP Fields ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (index) {
                      return _buildOtpBox(
                        context: context,
                        controller: controller.otpControllers[index],
                        focusNode: controller.focusNodes[index],
                        index: index,
                        otpController: controller,
                      );
                    }),
                  ),
                  SizedBox(height: screenHeight * 0.018),

                  // ── Countdown Timer ──
                  Center(
                    child: Text(
                      controller.timerText,
                      style: TextStyle(
                        fontSize: 14,
                        color: ColorConstants.black,
                        fontFamily: FontConstant.archivoMedium,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.025),

                  // ── Resend Code ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${AppConstants.dontReceiveCodeText.tr} ',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: ColorConstants.grey888,
                          fontFamily: FontConstant.archivoRegular,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      GestureDetector(
                        onTap: controller.isTimerRunning
                            ? null
                            : controller.onResend,
                        child: Text(
                          AppConstants.resendText.tr,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: controller.isTimerRunning
                                ? ColorConstants.greyBB
                                : ColorConstants.black,
                            fontFamily: FontConstant.archivoBold,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.04),

                  // ── Verify Button ──
                  PrimaryActionButton(
                    onPressed: controller.onVerify,
                    text: AppConstants.verifyText.tr,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Single OTP Box ──
  Widget _buildOtpBox({
    required BuildContext context,
    required TextEditingController controller,
    required FocusNode focusNode,
    required int index,
    required OtpController otpController,
  }) {
    return Container(
      width: screenWidth * 0.16,
      height: screenWidth * 0.16,
      margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.02),
      decoration: BoxDecoration(
        color: ColorConstants.greyF5,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: focusNode.hasFocus
              ? ColorConstants.grey888
              : ColorConstants.greyE8,
          width: focusNode.hasFocus ? 1.2 : 1,
        ),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        textAlign: TextAlign.center,
        textAlignVertical: TextAlignVertical.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        obscureText: false,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: ColorConstants.black,
          fontFamily: FontConstant.archivoBold,
        ),
        decoration: const InputDecoration(
          counterText: '',
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (value) {
          otpController.onOtpChanged(value, index, context);
        },
      ),
    );
  }
}
