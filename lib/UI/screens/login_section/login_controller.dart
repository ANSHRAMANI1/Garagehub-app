import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/services/auth_service.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// LOGIN CONTROLLER
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class LoginController extends GetxController {
  // ── Text Controllers ──
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // ── State ──
  bool obscurePassword = true;
  bool rememberMe = false;
  bool isLoading = false;
  bool isGoogleLoading = false;

  // ── Toggle Password Visibility ──
  void togglePasswordVisibility() {
    obscurePassword = !obscurePassword;
    update();
  }

  // ── Toggle Remember Me ──
  void toggleRememberMe(bool? value) {
    rememberMe = value ?? false;
    update();
  }

  // ── Login ──
  void onLogin() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar(
        AppConstants.errorText.tr,
        AppConstants.fillAllFieldsText.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: ColorConstants.redAccent,
        colorText: ColorConstants.white,
      );
      return;
    }

    isLoading = true;
    update();

    final userCredential = await AuthService.to.loginWithEmailAndPassword(
      email,
      password,
    );

    if (userCredential != null) {
      final user = userCredential.user;
      if (user == null) {
        await AuthService.to.signOut();
        Get.snackbar(
          AppConstants.verificationRequiredText.tr,
          AppConstants.verifyEmailBeforeLoginText.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: ColorConstants.orange,
          colorText: ColorConstants.white,
        );
      } else {
        Get.snackbar(
          AppConstants.successText.tr,
          AppConstants.loginSuccessfulText.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: ColorConstants.green,
          colorText: ColorConstants.white,
        );
        await AuthService.to.navigateToHome();
      }
    }

    isLoading = false;
    update();
  }

  // ── Google Login ──
  void onGoogleLogin() async {
    isGoogleLoading = true;
    update();

    final userCredential = await AuthService.to.signInWithGoogle();

    isGoogleLoading = false;
    update();

    if (userCredential != null) {
      Get.snackbar(
        AppConstants.successText.tr,
        AppConstants.googleLoginSuccessfulText.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: ColorConstants.green,
        colorText: ColorConstants.white,
      );
      await AuthService.to.navigateToHome();
    }
  }

  // ── Forgot Password ──
  void onForgotPasswordTap() {
    Get.toNamed(RoutesConstants.forgotPasswordScreen);
  }

  // ── Navigate to Sign Up ──
  void onSignUpTap() {
    Get.offNamed(RoutesConstants.registerScreen);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
