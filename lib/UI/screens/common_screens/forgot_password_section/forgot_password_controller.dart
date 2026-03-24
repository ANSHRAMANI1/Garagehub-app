import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/services/auth_service.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';

class ForgotPasswordController extends GetxController {
  final TextEditingController emailController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email address';
    }
    if (!GetUtils.isEmail(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  bool isLoading = false;

  void onSendPressed() async {
    if (formKey.currentState?.validate() ?? false) {
      isLoading = true;
      update();

      final email = emailController.text.trim();
      final success = await AuthService.to.sendPasswordResetEmail(email);

      isLoading = false;
      update();

      if (success) {
        Get.snackbar(
          AppConstants.successText.tr,
          AppConstants.passwordResetLinkSentText.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: ColorConstants.green,
          colorText: ColorConstants.white,
        );
        Get.back(); // Back to login
      }
    }
  }

  void onBackToLogin() {
    Get.back();
  }
}
