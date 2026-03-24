import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

import 'change_password_setting_controller.dart';

class ChangePasswordSettingScreen
    extends GetView<ChangePasswordSettingController> {
  const ChangePasswordSettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ChangePasswordSettingController>(
      init: ChangePasswordSettingController(),
      builder: (ChangePasswordSettingController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: AppBar(
            backgroundColor: ColorConstants.backgroundColor,
            surfaceTintColor: Colors.transparent,
            elevation: 3,
            shadowColor: Colors.black.withValues(alpha: 0.12),
            leadingWidth: screenWidth * 0.14,
            leading: Padding(
              padding: EdgeInsets.only(left: screenWidth * 0.05),
              child: CommonBackButton(
                onTap: controller.onBack,
                size: screenHeight * 0.04,
                iconSize: 15,
                backgroundColor: ColorConstants.sectionBgGrey,
                iconColor: ColorConstants.blackIcon,
              ),
            ),
            titleSpacing: screenWidth * 0.035,
            title: Text(
              'Change Password',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: ColorConstants.black,
                fontFamily: FontConstant.archivoBold,
              ),
            ),
          ),
          body: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(height: screenHeight * 0.025),
                  Text(
                    'Change your password',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                      color: ColorConstants.black,
                      fontFamily: FontConstant.archivoBold,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.008),
                  Text(
                    'Please enter your current password to change your password.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: ColorConstants.grey888,
                      fontFamily: FontConstant.archivoRegular,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.045),
                  buildLabel('Current  Password'),
                  SizedBox(height: screenHeight * 0.008),
                  AppTextField(
                    controller: controller.currentPasswordController,
                    hintText: 'Enter your current password',
                    obscureText: controller.isCurrentPasswordVisible,
                    focusNode: controller.currentPasswordFocusNode,
                    suffixIcon: IconButton(
                      onPressed: controller.toggleCurrentPasswordVisibility,
                      icon: Icon(
                        controller.isCurrentPasswordVisible
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: ColorConstants.grey888,
                        size: screenHeight * 0.024,
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.022),
                  buildLabel('New Password'),
                  SizedBox(height: screenHeight * 0.008),
                  AppTextField(
                    controller: controller.newPasswordController,
                    hintText: 'Enter your new password',
                    obscureText: controller.isNewPasswordVisible,
                    focusNode: controller.newPasswordFocusNode,
                    suffixIcon: IconButton(
                      onPressed: controller.toggleNewPasswordVisibility,
                      icon: Icon(
                        controller.isNewPasswordVisible
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: ColorConstants.grey888,
                        size: screenHeight * 0.024,
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.022),
                  buildLabel('Change Password'),
                  SizedBox(height: screenHeight * 0.008),
                  AppTextField(
                    controller: controller.confirmPasswordController,
                    hintText: 'Enter your password again',
                    obscureText: controller.isConfirmPasswordVisible,
                    focusNode: controller.confirmPasswordFocusNode,
                    suffixIcon: IconButton(
                      onPressed: controller.toggleConfirmPasswordVisibility,
                      icon: Icon(
                        controller.isConfirmPasswordVisible
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: ColorConstants.grey888,
                        size: screenHeight * 0.024,
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.008),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: controller.onForgotPassword,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Forgot password?',
                        style: TextStyle(
                          fontSize: 13,
                          color: ColorConstants.grey888,
                          fontFamily: FontConstant.archivoRegular,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: EdgeInsets.only(bottom: screenHeight * 0.02),
                    child: PrimaryActionButton(
                      onPressed: controller.onChangePassword,
                      text: 'Change password',
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: ColorConstants.black,
        fontFamily: FontConstant.archivoMedium,
      ),
    );
  }
}
