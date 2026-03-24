import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/models/notification_models.dart';
import '../../../../infrastructure/commons/screen_utils.dart';
import 'notification_controller.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// NOTIFICATION SCREEN
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class NotificationScreen extends GetView<NotificationController> {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NotificationController>(
      init: NotificationController(),
      builder: (NotificationController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,

          // ── App Bar ──
          appBar: AppBar(
            backgroundColor: ColorConstants.backgroundColor,
            surfaceTintColor: Colors.transparent,
            elevation: 3,
            shadowColor: Colors.black.withValues(alpha: 0.12),
            scrolledUnderElevation: 3,
            leadingWidth: screenWidth * 0.12,
            leading: Padding(
              padding: EdgeInsets.only(left: screenWidth * 0.04),
              child: CommonBackButton(onTap: () => Get.back()),
            ),
            title: Text(
              AppConstants.notificationText.tr,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: ColorConstants.black,
                fontFamily: FontConstant.archivoBold,
                letterSpacing: -0.2,
              ),
            ),
            titleSpacing: 0,
          ),

          // ── Body ──
          body: controller.groupedNotifications.isEmpty
              ? _buildEmpty()
              : ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.045,
                    vertical: screenHeight * 0.008,
                  ),
                  itemCount: controller.groupedNotifications.length,
                  itemBuilder: (context, index) {
                    final group = controller.groupedNotifications[index];
                    return _buildGroup(group);
                  },
                ),
        );
      },
    );
  }

  // ── Notification Group (Date Header + Items) ──
  Widget _buildGroup(NotificationGroup group) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: screenHeight * 0.018),

        // Date Header
        Text(
          group.dateLabel,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: ColorConstants.black,
            fontFamily: FontConstant.archivoBold,
            letterSpacing: 0.1,
          ),
        ),
        SizedBox(height: screenHeight * 0.008),

        // Notification Items
        ...group.items.map((item) => _buildNotificationItem(item)),
      ],
    );
  }

  // ── Single Notification Item ──
  Widget _buildNotificationItem(NotificationItem item) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenHeight * 0.008),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Icon Avatar ──
          Container(
            width: screenWidth * 0.11,
            height: screenWidth * 0.11,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: ColorConstants.greyE8, width: 1),
              color: ColorConstants.white,
            ),
            child: Center(
              child: Icon(
                Icons.warning_amber_rounded,
                size: screenHeight * 0.022,
                color: ColorConstants.grey888,
              ),
            ),
          ),
          SizedBox(width: screenWidth * 0.03),

          // ── Message ──
          Expanded(child: _buildRichMessage(item.message)),
          SizedBox(width: screenWidth * 0.02),

          // ── Time ──
          Text(
            item.time,
            style: TextStyle(
              fontSize: 11.5,
              color: ColorConstants.grey888,
              fontFamily: FontConstant.archivoRegular,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  // ── Rich Text Message (bold highlights) ──
  Widget _buildRichMessage(List<TextSegment> segments) {
    return RichText(
      text: TextSpan(
        children: segments.map((seg) {
          return TextSpan(
            text: seg.text,
            style: TextStyle(
              fontSize: 13,
              color: ColorConstants.black,
              fontFamily: seg.isBold
                  ? FontConstant.archivoBold
                  : FontConstant.archivoRegular,
              fontWeight: seg.isBold ? FontWeight.w600 : FontWeight.w400,
              height: 1.45,
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Empty State ──
  Widget _buildEmpty() {
    return Center(
      child: Text(
        AppConstants.noNotificationTitleText.tr,
        style: TextStyle(
          fontSize: 14,
          color: ColorConstants.grey888,
          fontFamily: FontConstant.archivoRegular,
        ),
      ),
    );
  }
}
