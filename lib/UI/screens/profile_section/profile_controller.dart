import 'dart:io';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_dialogue.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/services/auth_service.dart';
import 'package:garage_hub/infrastructure/services/profile_service.dart';
import 'package:garage_hub/infrastructure/shared/shared_preference_service.dart';
import 'package:garage_hub/infrastructure/commons/constants/storage_constants.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// PROFILE SETTING CONTROLLER
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class ProfileController extends GetxController {
  // ── User Info ──
  String userName = 'Ravi Patel';
  String userEmail = 'ravi.patel@example.com';
  File? profileImagePath;
  String profileImageUrl = '';

  // ── Theme ──
  bool isDarkMode = false;
  bool isLoggingOut = false;
  bool isLoading = true;

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    isLoading = true;
    update();
    try {
      final profile = await ProfileService.to.getProfile();
      userName = profile.name;
      userEmail = profile.email;
      profileImageUrl = profile.photoUrl;
    } catch (_) {
      final user = AuthService.to.firebaseUser.value;
      userName = user?.displayName?.trim().isNotEmpty == true
          ? user!.displayName!.trim()
          : await SharedPreferenceService.getStringValue(
                StorageConstants.userName,
              ) ??
              AppConstants.defaultUserNameText.tr;
      userEmail = user?.email?.trim().isNotEmpty == true
          ? user!.email!.trim()
          : await SharedPreferenceService.getUserDetail ?? '';
      profileImageUrl =
          await SharedPreferenceService.getStringValue(StorageConstants.userPhoto) ??
              '';
    } finally {
      isLoading = false;
    }
    update();
  }

  // ── Pick Profile Image ──
  Future<void> onPickImage() async {
    Get.toNamed(RoutesConstants.editProfileScreen);
  }

  // ── Edit Profile (AppBar icon) ──
  void onEditProfile() {
    Get.toNamed(RoutesConstants.myProfileScreen);
  }

  // ── Menu Actions ──
  void onPersonalInformation() {
    Get.toNamed(RoutesConstants.myProfileScreen);
  }

  void onNotifications() {
    Get.toNamed(RoutesConstants.notificationSettingScreen);
  }

  void onLanguage() {
    Get.toNamed(RoutesConstants.profileLanguageScreen);
  }

  // ── Toggle Dark Mode ──
  void toggleTheme(bool value) {
    isDarkMode = value;
    // TODO: Apply theme globally
    // Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
    update();
  }

  void onChangePassword() {
    Get.toNamed(RoutesConstants.changePasswordSettingProfileScreen);
  }

  void onSignOut() {
    showLogoutDialog(
      onNextCallback: () async {
        if (isLoggingOut) return;

        isLoggingOut = true;
        update();

        try {
          await AuthService.to.signOutAndRedirectToLogin();
        } finally {
          isLoggingOut = false;
          update();
        }
      },
      onCancelCallback: () {
        // Optional: Handle cancel action
      },
    );
  }
}
