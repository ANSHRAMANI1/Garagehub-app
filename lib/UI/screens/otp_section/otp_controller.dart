import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// OTP CONTROLLER
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class OtpController extends GetxController {
  // ── Email (pass via Get.arguments or constructor) ──
  String email = Get.arguments?['email'] ?? 'abs123@gmail.com';

  // ── OTP Text Controllers & Focus Nodes ──
  final List<TextEditingController> otpControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );
  final List<FocusNode> focusNodes = List.generate(4, (_) => FocusNode());

  // ── Timer ──
  Timer? _timer;
  int _remainingSeconds = 119; // 1:59
  bool isTimerRunning = true;

  String get timerText {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void onInit() {
    super.onInit();
    _startTimer();

    // Rebuild UI when any focus node changes
    for (final node in focusNodes) {
      node.addListener(() => update());
    }
  }

  // ── Start Countdown ──
  void _startTimer() {
    isTimerRunning = true;
    _remainingSeconds = 119;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 0) {
        timer.cancel();
        isTimerRunning = false;
      } else {
        _remainingSeconds--;
      }
      update();
    });
  }

  // ── OTP Input Handler ──
  void onOtpChanged(String value, int index, BuildContext context) {
    if (value.isNotEmpty) {
      // Move to next box
      if (index < 3) {
        FocusScope.of(context).requestFocus(focusNodes[index + 1]);
      } else {
        // Last box — close keyboard
        FocusScope.of(context).unfocus();
      }
    } else {
      // Move to previous box on delete
      if (index > 0) {
        FocusScope.of(context).requestFocus(focusNodes[index - 1]);
      }
    }
    update();
  }

  // ── Get OTP String ──
  String get otpCode => otpControllers.map((c) => c.text).join();

  // ── Verify ──
  void onVerify() {
    if (otpCode.length < 4) {
      Get.snackbar(
        AppConstants.errorText.tr,
        AppConstants.enterFourDigitOtpText.tr,
      );
      return;
    }
    // TODO: Implement OTP verification API call
    // For now, navigate to reset password screen
    Get.toNamed(RoutesConstants.resetPasswordScreen);
  }

  // ── Resend ──
  void onResend() {
    // Clear all fields
    for (final c in otpControllers) {
      c.clear();
    }
    FocusScope.of(Get.context!).requestFocus(focusNodes[0]);
    _startTimer();
    // TODO: Trigger resend OTP API call
  }

  // ── Back Navigation ──
  void onBack() {
    Get.back();
  }

  @override
  void onClose() {
    _timer?.cancel();
    for (final c in otpControllers) {
      c.dispose();
    }
    for (final f in focusNodes) {
      f.dispose();
    }
    super.onClose();
  }
}
