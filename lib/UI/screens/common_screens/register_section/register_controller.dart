import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/services/auth_service.dart';
import 'package:get/get.dart';

import '../../../../infrastructure/commons/constants/app_constants.dart';
import '../../../../infrastructure/commons/constants/app_routes.dart';


/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// REGISTER CONTROLLER
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class RegisterController extends GetxController {
  // ── Singleton accessor ──
  static RegisterController get to =>
      Get.isRegistered<RegisterController>()
          ? Get.find<RegisterController>()
          : Get.put(RegisterController());

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  Variables
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  bool isLoading = false;
  bool isGoogleLoading = false;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  String? selectedRole = AppConstants.customerText;

  final List<String> roles = [
    AppConstants.mechanicText,
    AppConstants.customerText,
    AppConstants.receptionistText,
    AppConstants.inventoryManagerRoleText,
  ];

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  Lifecycle
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  @override
  void onInit() {
    super.onInit();
    log('RegisterController → onInit');
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  Methods
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  void togglePasswordVisibility() {
    obscurePassword = !obscurePassword;
    update();
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword = !obscureConfirmPassword;
    update();
  }

  void selectRole(String? role) {
    selectedRole = role;
    update();
    log('RegisterController → selected role: $role');
  }

  void onSignUp() async {
    log('RegisterController → sign up with email: ${emailController.text}');
    
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      Get.snackbar('Error', 'Please fill all fields', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }
    if (!GetUtils.isEmail(email)) {
      Get.snackbar('Error', 'Please enter a valid email address', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }
    if (password != confirmPassword) {
      Get.snackbar('Error', 'Passwords do not match', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }
    if (password.length < 6) {
      Get.snackbar('Error', 'Password must be at least 6 characters', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    if (selectedRole == null || selectedRole!.isEmpty) {
      Get.snackbar('Error', 'Please select a user role', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    isLoading = true;
    update();

    final userCredential = await AuthService.to.registerWithEmailAndPassword(email, password, selectedRole!);
    
    isLoading = false;
    update();

    if (userCredential != null) {
      Get.snackbar(
        'Success', 
        'Registration successful. Please check your email to verify your account.', 
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      Get.offNamed(RoutesConstants.loginScreen);
    }
  }

  void onSignUpWithGoogle() async {
    log('RegisterController → sign up with Google requested');
          
    isGoogleLoading = true;
    update();

    // Pass `isRegister` and `role` to auth service methods
    final userCredential = await AuthService.to.signInWithGoogle(isRegister: true, role: AppConstants.customerText);

    isGoogleLoading = false;
    update();

    if (userCredential != null) {
      Get.snackbar(
        'Success', 
        'Google Sign-In successful. Registered as Customer.', 
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      await AuthService.to.navigateToHome();
    }
  }

  void onLoginTap() {
    log('RegisterController → navigate to login');
    Get.offNamed(RoutesConstants.loginScreen);
  }
}
