import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/UI/screens/notification_setting_section/notification_setting_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class NotificationSettingScreen extends GetView<NotificationSettingController> {
  const NotificationSettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NotificationSettingController>(
      init: NotificationSettingController(),
      builder: (NotificationSettingController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: AppBar(
            backgroundColor: ColorConstants.backgroundColor,
            surfaceTintColor: Colors.transparent,
            elevation: 3,
            shadowColor: Colors.black.withValues(alpha: 0.12),
            scrolledUnderElevation: 3,
            leadingWidth: screenWidth * 0.14,
            leading: Padding(
              padding: EdgeInsets.only(left: screenWidth * 0.04),
              child: CommonBackButton(onTap: controller.onBack),
            ),
            titleSpacing: screenWidth * 0.035,
            title: Text(
              controller.screenTitle,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.black,
                fontFamily: FontConstant.archivoBold,
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              screenWidth * 0.04,
              screenHeight * 0.02,
              screenWidth * 0.04,
              screenHeight * 0.04,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _buildSectionTitle(controller.notificationSectionTitle),
                SizedBox(height: screenHeight * 0.02),
                _buildSwitchRow(
                  title: 'Enable Desktop Notification',
                  description:
                      'Receive notification all of the messages, contracts, documents.',
                  value: controller.isDesktopNotificationEnabled,
                  onChanged: controller.toggleDesktopNotification,
                ),
                _buildSectionDivider(),
                _buildSwitchRow(
                  title: 'Enable Unread Notification Budge',
                  description:
                      'Shows a red badge on the app icon when you have unread message',
                  value: controller.isUnreadBadgeEnabled,
                  onChanged: controller.toggleUnreadBadge,
                ),
                _buildSectionDivider(),
                _buildDropDownRow(controller),
                SizedBox(height: screenHeight * 0.03),
                _buildSectionTitle(controller.emailSectionTitle),
                SizedBox(height: screenHeight * 0.02),
                _buildSwitchRow(
                  title: 'Communication Emails',
                  description:
                      'Receive emails for messages, contracts, documents.',
                  value: controller.isCommunicationEmailEnabled,
                  onChanged: controller.toggleCommunicationEmail,
                ),
                SizedBox(height: screenHeight * 0.03),
                _buildSectionTitle(controller.soundSectionTitle),
                SizedBox(height: screenHeight * 0.02),
                _buildSwitchRow(
                  title: 'Disable all notification ounds',
                  description:
                      'Mute notification all of the messages, contracts, documents.',
                  value: controller.isSoundDisabled,
                  onChanged: controller.toggleMuteSounds,
                ),
                _buildSectionDivider(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Colors.black,
        fontFamily: FontConstant.archivoBold,
      ),
    );
  }

  Widget _buildSwitchRow({
    required String title,
    required String description,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: screenHeight * 0.018),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ),
                SizedBox(height: screenHeight * 0.006),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF969696),
                    height: 1.45,
                    fontFamily: FontConstant.archivoRegular,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: screenWidth * 0.035),
          _buildSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _buildDropDownRow(NotificationSettingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Push notification time-out',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black,
            fontFamily: FontConstant.archivoMedium,
          ),
        ),
        SizedBox(height: screenHeight * 0.012),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFD7D7D7)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: controller.selectedTimeOut,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Color(0xFF8A8A8A),
              ),
              dropdownColor: Colors.white,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: Colors.black,
                fontFamily: FontConstant.archivoRegular,
              ),
              items: controller.timeOutOptions
                  .map(
                    (String value) => DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    ),
                  )
                  .toList(),
              onChanged: controller.selectTimeOut,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSwitch({
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SizedBox(
      width: 38,
      height: 22,
      child: FittedBox(
        fit: BoxFit.fill,
        child: Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: Colors.white,
          activeTrackColor: Colors.black,
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: const Color(0xFFDEDEDE),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }

  Widget _buildSectionDivider() {
    return Padding(
      padding: EdgeInsets.only(bottom: screenHeight * 0.018),
      child: Divider(height: 1, thickness: 1, color: const Color(0xFFE2E2E2)),
    );
  }
}
