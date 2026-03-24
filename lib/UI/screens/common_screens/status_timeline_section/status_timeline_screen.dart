import 'package:flutter/material.dart';
import 'package:garage_hub/UI/screens/common_screens/status_timeline_section/status_timeline_controller.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/models/job_card_details_model.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class StatusTimelineScreen extends GetView<StatusTimelineController> {
  const StatusTimelineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StatusTimelineController>(
      init: StatusTimelineController(),
      builder: (StatusTimelineController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: AppBar(
            backgroundColor: ColorConstants.backgroundColor,
            surfaceTintColor: Colors.transparent,
            elevation: 6,
            shadowColor: Colors.black.withValues(alpha: 0.12),
            scrolledUnderElevation: 6,
            leadingWidth: w * 0.12,
            leading: Padding(
              padding: EdgeInsets.only(left: w * 0.035),
              child: CommonBackButton(onTap: Get.back),
            ),
            titleSpacing: 0,
            title: const Text(
              'Status Timeline',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black,
                fontFamily: FontConstant.archivoMedium,
              ),
            ),
          ),
          body: ListView.builder(
            padding: EdgeInsets.fromLTRB(
              w * 0.05,
              h * 0.02,
              w * 0.05,
              h * 0.04,
            ),
            itemCount: controller.timelineItems.length,
            itemBuilder: (BuildContext context, int index) {
              final item = controller.timelineItems[index];
              final bool isLast = index == controller.timelineItems.length - 1;
              return _TimelineItemCard(item: item, isLast: isLast);
            },
          ),
        );
      },
    );
  }
}

class _TimelineItemCard extends StatelessWidget {
  const _TimelineItemCard({required this.item, required this.isLast});

  final JobCardTimelineItem item;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: w * 0.10,
            child: Column(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(
                      color: item.isCompleted
                          ? Colors.black
                          : const Color(0xFF8D8D8D),
                      width: item.isCompleted ? 2 : 1.6,
                    ),
                  ),
                  child: item.isCompleted
                      ? Center(
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.black,
                              shape: BoxShape.circle,
                            ),
                          ),
                        )
                      : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: EdgeInsets.symmetric(vertical: h * 0.006),
                      color: item.isCompleted
                          ? Colors.black
                          : const Color(0xFF9A9A9A),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: w * 0.03),
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: isLast ? 0 : h * 0.05),
              padding: EdgeInsets.symmetric(
                horizontal: w * 0.05,
                vertical: h * 0.022,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE2E2E2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                      fontFamily: FontConstant.archivoMedium,
                    ),
                  ),
                  SizedBox(height: h * 0.008),
                  Text(
                    item.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF444444),
                      fontFamily: FontConstant.archivoRegular,
                      height: 1.45,
                    ),
                  ),
                  SizedBox(height: h * 0.012),
                  Text(
                    item.timestamp,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF4D4D4D),
                      fontFamily: FontConstant.archivoMedium,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
