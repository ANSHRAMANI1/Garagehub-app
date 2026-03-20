import 'dart:async';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/storage_constants.dart';
import 'package:garage_hub/infrastructure/services/auth_service.dart';
import 'package:garage_hub/infrastructure/shared/shared_preference_service.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {

  @override
  void onInit() {
    super.onInit();
    _checkAuthenticationStatus();
  }

  Future<void> _checkAuthenticationStatus() async {
    try {
      final bool isLoggedIn = await AuthService.to.hasActiveSession();

      Timer(const Duration(seconds: 3), () async {
        if (isLoggedIn) {
          await AuthService.to.navigateToHome();
        } else {
          await _navigateForUnauthenticated();
        }
      });
    } catch (e) {
      Timer(const Duration(seconds: 3), () async {
        await _navigateForUnauthenticated();
      });
    }
  }

  Future<void> _navigateForUnauthenticated() async {
    final bool? shouldShowOnboard =
        await SharedPreferenceService.getBoolValue(
          StorageConstants.showOnboard,
        );
    if (shouldShowOnboard == null || shouldShowOnboard == true) {
      Get.offAllNamed(RoutesConstants.onBoardScreen);
      return;
    }

    final String? selectedLanguage =
        await SharedPreferenceService.getStringValue(
          StorageConstants.selectedLanguage,
        );
    if (selectedLanguage == null || selectedLanguage.isEmpty) {
      Get.offAllNamed(RoutesConstants.languageSelectionScreen);
      return;
    }

    Get.offAllNamed(RoutesConstants.loginScreen);
  }

}
