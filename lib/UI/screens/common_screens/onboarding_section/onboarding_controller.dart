import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// ONBOARDING CONTROLLER
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class OnboardingController extends GetxController {
  // ── State ──
  final PageController pageController = PageController();
  int currentPage = 0;

  // ── Page Change ──
  void onPageChanged(int index) {
    currentPage = index;
    update();
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
