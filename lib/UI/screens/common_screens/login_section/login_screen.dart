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
import 'login_controller.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// LOGIN SCREEN
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LoginController>(
      init: LoginController(),
      builder: (LoginController controller) {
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
                      AppConstants.loginText.tr,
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
                      AppConstants.loginDescText.tr,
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
                  // ── Login with Google Button ──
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
                          onPressed: controller.onGoogleLogin,
                          text: AppConstants.loginWithGoogleText.tr,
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
                  // ── Email ID Label ──
                  buildLabel(AppConstants.emailIdText.tr),
                  SizedBox(height: h * 0.008),

                  // ── Email TextField ──
                  AppTextField(
                    controller: controller.emailController,
                    hintText: AppConstants.enterEmailText.tr,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  SizedBox(height: h * 0.02),

                  // ── Password Label ──
                  buildLabel(AppConstants.passwordText.tr),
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
                  SizedBox(height: h * 0.005),

                  // ── Remember Me + Forgot Password Row ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Remember Me
                      Row(
                        children: [
                          SizedBox(
                            width: w * 0.05,
                            height: h * 0.02,
                            child: Checkbox(
                              value: controller.rememberMe,
                              onChanged: controller.toggleRememberMe,
                              activeColor: ColorConstants.primaryBtnColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(3),
                              ),
                              side: BorderSide(
                                color: ColorConstants.greyBB,
                                width: 1.5,
                              ),
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                          SizedBox(width: w * 0.02),
                          Text(
                            AppConstants.rememberMeText.tr,
                            style: TextStyle(
                              fontSize: 13,
                              color: ColorConstants.grey888,
                              fontFamily: FontConstant.archivoRegular,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),

                      // Forgot Password
                      // GestureDetector(
                      //   onTap: controller.onForgotPasswordTap,
                      //   child: Text(
                      //     AppConstants.forgotPasswordText.tr,
                      //     style: TextStyle(
                      //       fontSize: 13,
                      //       color: ColorConstants.grey888,
                      //       fontFamily: FontConstant.archivoRegular,
                      //       fontWeight: FontWeight.w400,
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                  SizedBox(height: h * 0.03),

                  // ── Login Button ──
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
                          onPressed: controller.onLogin,
                          text: AppConstants.loginText.tr,
                        ),
                  SizedBox(height: h * 0.02),





                  // ── Don't have an account ──
                  Center(
                    child: RichText(
                      text: TextSpan(
                        text: '${AppConstants.dontHaveAccountText.tr} ',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: ColorConstants.grey888,
                          fontFamily: FontConstant.archivoRegular,
                          fontWeight: FontWeight.w400,
                        ),
                        children: [
                          TextSpan(
                            text: AppConstants.signUpText.tr,
                            style: TextStyle(
                              color: ColorConstants.authLinkTextColor,
                              fontFamily: FontConstant.archivoBold,
                              fontWeight: FontWeight.w600,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = controller.onSignUpTap,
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

  Widget buildLabel(String text) {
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
}
