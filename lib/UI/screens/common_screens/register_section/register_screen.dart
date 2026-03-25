import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/image_constants.dart';
import '../../../../infrastructure/commons/screen_utils.dart';
import 'register_controller.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// REGISTER SCREEN
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class RegisterScreen extends GetView<RegisterController> {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RegisterController>(
      init: RegisterController(),
      builder: (RegisterController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,

          // ── Body ──
          body: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: w * 0.06),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: h * 0.06),

                  // ── Title ──
                  Center(
                    child: Text(
                      AppConstants.signUpText.tr,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: ColorConstants.black,
                        fontFamily: FontConstant.archivoBold,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  SizedBox(height: h * 0.008),

                  // ── Subtitle ──
                  Center(
                    child: Text(
                      AppConstants.createAccountDescText.tr,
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
                  SizedBox(height: h * 0.05),

                  // ── Sign Up with Google Button ──
                  controller.isGoogleLoading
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
                          onPressed: controller.onSignUpWithGoogle,
                          text: AppConstants.signUpWithGoogleText.tr,
                          backgroundColor: ColorConstants.white,
                          borderColor: ColorConstants.primaryBtnBorderColor,
                          icon: Image.asset(
                            ImageConstants.googleIcon,
                            width: w * 0.055,
                            height: h * 0.025,
                            fit: BoxFit.contain,
                          ),
                        ),
                  SizedBox(height: h * 0.02),

                  // ── OR Divider ──
                  Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: ColorConstants.authDividerTextColor,
                          thickness: 1,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: w * 0.03),
                        child: Text(
                          AppConstants.orText.tr,
                          style: TextStyle(
                            fontSize: 12,
                            color: ColorConstants.authDividerTextColor,
                            fontFamily: FontConstant.archivoMedium,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color: ColorConstants.authDividerTextColor,
                          thickness: 1,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: h * 0.02),

                  // ── User Role Label ──
                  _buildLabel(AppConstants.selectRoleText.tr),
                  SizedBox(height: h * 0.008),

                  // ── User Role Dropdown ──
                  _buildDropdown(controller),
                  SizedBox(height: h * 0.02),

                  // ── Email ID Label ──
                  _buildLabel(AppConstants.emailIdText.tr),
                  SizedBox(height: h * 0.008),

                  // ── Email TextField ──
                  AppTextField(
                    controller: controller.emailController,
                    hintText: AppConstants.enterEmailText.tr,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  SizedBox(height: h * 0.02),

                  // ── Password Label ──
                  _buildLabel(AppConstants.enterPasswordText.tr),
                  SizedBox(height: h * 0.008),

                  // ── Password TextField ──
                  AppTextField(
                    controller: controller.passwordController,
                    hintText: AppConstants.enterYourPasswordText.tr,
                    obscureText: controller.obscurePassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        controller.obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: ColorConstants.greyBB,
                        size: h * 0.025,
                      ),
                      onPressed: controller.togglePasswordVisibility,
                    ),
                  ),
                  SizedBox(height: h * 0.02),

                  // ── Confirm Password Label ──
                  _buildLabel(AppConstants.confirmYourPassText.tr),
                  SizedBox(height: h * 0.008),

                  // ── Confirm Password TextField ──
                  AppTextField(
                    controller: controller.confirmPasswordController,
                    hintText: AppConstants.enterYourPasswordAgainText.tr,
                    obscureText: controller.obscureConfirmPassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        controller.obscureConfirmPassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: ColorConstants.greyBB,
                        size: h * 0.025,
                      ),
                      onPressed: controller.toggleConfirmPasswordVisibility,
                    ),
                  ),
                  SizedBox(height: h * 0.02),

                  // ── Sign Up Button ──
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
                          onPressed: controller.onSignUp,
                          text: AppConstants.signUpText.tr,
                        ),
                  SizedBox(height: h * 0.02),

                  // ── Already have an account ──
                  Center(
                    child: RichText(
                      text: TextSpan(
                        text: '${AppConstants.alreadyHaveAccountText.tr} ',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: ColorConstants.grey888,
                          fontFamily: FontConstant.archivoRegular,
                          fontWeight: FontWeight.w400,
                        ),
                        children: [
                          TextSpan(
                            text: AppConstants.loginText.tr,
                            style: TextStyle(
                              color: ColorConstants.authLinkTextColor,
                              fontFamily: FontConstant.archivoBold,
                              fontWeight: FontWeight.w600,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = controller.onLoginTap,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: h * 0.04),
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
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: ColorConstants.black,
        fontFamily: FontConstant.archivoMedium,
        letterSpacing: 0.1,
      ),
    );
  }

  Widget _buildDropdown(RegisterController ctrl) {
    return Container(
      width: double.infinity,
      height: h * 0.065,
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ColorConstants.primaryBtnBorderColor,
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: ButtonTheme(
          alignedDropdown: true,
          child: DropdownButton<String>(
            value: ctrl.selectedRole,
            hint: Text(
              AppConstants.selectText.tr,
              style: TextStyle(
                fontSize: 14.5,
                color: ColorConstants.greyBB,
                fontFamily: FontConstant.archivoRegular,
                fontWeight: FontWeight.w400,
              ),
            ),
            icon: Icon(
              Icons.keyboard_arrow_down,
              color: ColorConstants.grey888,
              size: h * 0.028,
            ),
            isExpanded: true,
            style: TextStyle(
              fontSize: 14.5,
              color: ColorConstants.black,
              fontFamily: FontConstant.archivoRegular,
            ),
            borderRadius: BorderRadius.circular(12),
            dropdownColor: ColorConstants.white,
            padding: EdgeInsets.symmetric(horizontal: w * 0.01),
            items: ctrl.roles.map((String role) {
              return DropdownMenuItem<String>(value: role, child: Text(role));
            }).toList(),
            onChanged: ctrl.selectRole,
          ),
        ),
      ),
    );
  }
}
