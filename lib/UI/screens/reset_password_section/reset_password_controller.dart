import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';

class ResetPasswordController extends GetxController {
  late TextEditingController newPasswordController;
  late TextEditingController confirmPasswordController;
  late FocusNode newPasswordFocusNode;
  late FocusNode confirmPasswordFocusNode;

  bool isNewPasswordVisible = true;
  bool isConfirmPasswordVisible = true;

  @override
  void onInit() {
    super.onInit();
    newPasswordController = TextEditingController();
    confirmPasswordController = TextEditingController();
    newPasswordFocusNode = FocusNode();
    confirmPasswordFocusNode = FocusNode();

    // Add listeners to update UI when focus changes
    newPasswordFocusNode.addListener(() {
      update();
    });
    confirmPasswordFocusNode.addListener(() {
      update();
    });
  }

  @override
  void onClose() {
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    newPasswordFocusNode.dispose();
    confirmPasswordFocusNode.dispose();
    super.onClose();
  }

  // ── Toggle Password Visibility ──
  void toggleNewPasswordVisibility() {
    isNewPasswordVisible = !isNewPasswordVisible;
    update();
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible = !isConfirmPasswordVisible;
    update();
  }

  void onBack() {
    Get.back();
  }

  void onResetPassword() {
    final newPassword = newPasswordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    // Validation
    if (newPassword.isEmpty) {
      Get.snackbar(
        AppConstants.errorText.tr,
        AppConstants.enterNewPasswordErrorText.tr,
        backgroundColor: ColorConstants.red,
        colorText: ColorConstants.white,
      );
      return;
    }

    if (confirmPassword.isEmpty) {
      Get.snackbar(
        AppConstants.errorText.tr,
        AppConstants.confirmPasswordErrorText.tr,
        backgroundColor: ColorConstants.red,
        colorText: ColorConstants.white,
      );
      return;
    }

    if (newPassword != confirmPassword) {
      Get.snackbar(
        AppConstants.errorText.tr,
        AppConstants.passwordDoNotMatch.tr,
        backgroundColor: ColorConstants.red,
        colorText: ColorConstants.white,
      );
      return;
    }

    if (newPassword.length < 6) {
      Get.snackbar(
        AppConstants.errorText.tr,
        AppConstants.passwordMinLengthErrorText.tr,
        backgroundColor: ColorConstants.red,
        colorText: ColorConstants.white,
      );
      return;
    }

    // TODO: Implement actual password reset logic here
    // For now, show success message
    Get.snackbar(
      AppConstants.successText.tr,
      AppConstants.passwordResetSuccessText.tr,
      backgroundColor: ColorConstants.green,
      colorText: ColorConstants.white,
    );

    // Navigate back to login screen after successful reset
    Future.delayed(const Duration(seconds: 2), () {
      Get.offAllNamed(RoutesConstants.loginScreen);
    });
  }
}
