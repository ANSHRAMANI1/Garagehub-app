import 'package:flutter/material.dart';
import 'package:garage_hub/UI/screens/profile_section/profile_controller.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:shimmer/shimmer.dart';
import '../../../infrastructure/commons/screen_utils.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// PROFILE & SETTING SCREEN
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class ProfileSettingScreen extends GetView<ProfileController> {
  const ProfileSettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      init: ProfileController(),
      builder: (ProfileController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,

          // ── App Bar ──
          appBar: AppBar(
            backgroundColor: ColorConstants.backgroundColor,
            elevation: 2,
            shadowColor: ColorConstants.blackWithAlpha08,
            scrolledUnderElevation: 2,
            leadingWidth: screenWidth * 0.12,
            leading: Padding(
              padding: EdgeInsets.only(left: screenWidth * 0.04),
              child: CommonBackButton(onTap: () => Get.back()),
            ),
            title: Text(
              AppConstants.profileSettingText.tr,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: ColorConstants.black,
                fontFamily: FontConstant.archivoBold,
                letterSpacing: -0.2,
              ),
            ),
            titleSpacing: 0,
            actions: [
              // Edit Icon
              GestureDetector(
                onTap: controller.onEditProfile,
                child: Padding(
                  padding: EdgeInsets.only(right: screenWidth * 0.04),
                  child: Icon(
                    Icons.edit_outlined,
                    color: ColorConstants.black,
                    size: screenHeight * 0.026,
                  ),
                ),
              ),
            ],
          ),

          // ── Body ──
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
            child: Column(
              children: [
                SizedBox(height: screenHeight * 0.02),

                controller.isLoading
                    ? _buildProfileHeaderShimmer(context)
                    : _buildProfileHeader(controller),
                SizedBox(height: screenHeight * 0.02),

                // ── Settings Card ──
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F3F3),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE1E1E1)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.032, vertical: screenWidth * 0.032),
                    child: Column(
                      children: [
                        _buildMenuItem(
                          icon: Icons.person_outline,
                          label: AppConstants.personalInformationText.tr,
                          onTap: controller.onPersonalInformation,
                        ),
                        SizedBox(height: screenHeight * 0.01),
                        _buildMenuItem(
                          icon: Icons.notifications_none_outlined,
                          label: AppConstants.notificationsText.tr,
                          onTap: controller.onNotifications,
                        ),
                        SizedBox(height: screenHeight * 0.01),
                        _buildMenuItem(
                          icon: Icons.translate_outlined,
                          label: AppConstants.languageText.tr,
                          onTap: controller.onLanguage,
                        ),
                        // SizedBox(height: screenHeight * 0.01),
                        // _buildMenuItem(
                        //   icon: Icons.chat_bubble_outline_rounded,
                        //   label: AppConstants.themeText.tr,
                        //   trailing: _buildThemeToggle(controller),
                        //   dense: true,
                        // ),
                        SizedBox(height: screenHeight * 0.01),
                        _buildMenuItem(
                          icon: Icons.password_outlined,
                          label: AppConstants.changePasswordText.tr,
                          onTap: controller.onChangePassword,
                        ),
                        SizedBox(height: screenHeight * 0.01),
                        _buildMenuItem(
                          icon: Icons.logout_outlined,
                          label: AppConstants.signOutText.tr,
                          onTap: controller.onSignOut,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.025),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileHeader(ProfileController controller) {
    return Column(
      children: [
        // ── Profile Avatar ──
        Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Avatar Circle
              Container(
                width: screenWidth * 0.22,
                height: screenWidth * 0.22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ColorConstants.greyE8,
                  border: Border.all(
                    color: ColorConstants.greyE8,
                    width: 1.5,
                  ),
                ),
                child: controller.profileImagePath != null
                    ? ClipOval(
                        child: Image.file(
                          controller.profileImagePath!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : controller.profileImageUrl.isNotEmpty
                        ? ClipOval(
                            child: Image.network(
                              controller.profileImageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Icon(
                                Icons.image_outlined,
                                size: screenHeight * 0.04,
                                color: ColorConstants.grey888,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.image_outlined,
                            size: screenHeight * 0.04,
                            color: ColorConstants.grey888,
                          ),
              ),

              // Edit Badge
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: controller.onPickImage,
                  child: Container(
                    width: screenWidth * 0.07,
                    height: screenWidth * 0.07,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ColorConstants.black,
                      border: Border.all(
                        color: ColorConstants.white,
                        width: 1.5,
                      ),
                    ),
                    child: Icon(
                      Icons.edit,
                      size: screenHeight * 0.016,
                      color: ColorConstants.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: screenHeight * 0.01),

        // ── Name ──
        Text(
          controller.userName,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: ColorConstants.black,
            fontFamily: FontConstant.archivoBold,
            letterSpacing: -0.3,
          ),
        ),
        SizedBox(height: screenHeight * 0.002),

        // ── Email ──
        Text(
          controller.userEmail,
          style: TextStyle(
            fontSize: 13,
            color: ColorConstants.grey888,
            fontFamily: FontConstant.archivoRegular,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileHeaderShimmer(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: ColorConstants.greyE8,
      highlightColor: ColorConstants.white,
      child: Column(
        children: [
          Container(
            width: screenWidth * 0.22,
            height: screenWidth * 0.22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ColorConstants.greyE8,
            ),
          ),
          SizedBox(height: screenHeight * 0.012),
          Container(
            width: screenWidth * 0.32,
            height: screenHeight * 0.018,
            decoration: BoxDecoration(
              color: ColorConstants.greyE8,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          SizedBox(height: screenHeight * 0.006),
          Container(
            width: screenWidth * 0.42,
            height: screenHeight * 0.014,
            decoration: BoxDecoration(
              color: ColorConstants.greyE8,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ],
      ),
    );
  }

  // ── Menu Item Row ──
  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    VoidCallback? onTap,
    Widget? trailing,
    bool dense = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.045,
          vertical: dense ? screenHeight * 0.012 : screenHeight * 0.016,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFE9E9E9)),
        ),
        child: Row(
          children: [
            Icon(icon, size: screenHeight * 0.026, color: ColorConstants.black),
            SizedBox(width: screenWidth * 0.04),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: ColorConstants.black,
                  fontFamily: FontConstant.archivoMedium,
                ),
              ),
            ),
            trailing ??
                Icon(
                  Icons.chevron_right,
                  size: screenHeight * 0.026,
                  color: ColorConstants.grey888,
                ),
          ],
        ),
      ),
    );
  }
}
