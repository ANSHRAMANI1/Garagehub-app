import 'package:flutter/material.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
import 'package:garage_hub/UI/screens/common_screens/status_timeline_section/status_timeline_controller.dart';
import 'package:get/get.dart';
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
          appBar: CommonAppBar(
            title: 'Status Timeline',
            onBack: Get.back,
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
    final Color accentColor = ColorConstants.primaryBtnColor;
    final Color softAccentColor = ColorConstants.primaryBtnLightColor;
    final Color mutedAccentColor = ColorConstants.primaryBtnMediumLightColor;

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
                    color: item.isCompleted ? accentColor : ColorConstants.white,
                    border: Border.all(
                      color: item.isCompleted
                          ? accentColor
                          : mutedAccentColor,
                      width: item.isCompleted ? 2 : 1.6,
                    ),
                  ),
                  child: item.isCompleted
                      ? Center(
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: ColorConstants.white,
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
                          ? accentColor
                          : mutedAccentColor,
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
                color: item.isCompleted ? softAccentColor : ColorConstants.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: item.isCompleted ? mutedAccentColor : ColorConstants.greyE8,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: ColorConstants.blackWithAlpha06,
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: w * 0.028,
                      vertical: h * 0.006,
                    ),
                    decoration: BoxDecoration(
                      color: item.isCompleted ? accentColor : softAccentColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      item.isCompleted ? 'Completed' : 'Pending',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: item.isCompleted
                            ? ColorConstants.white
                            : accentColor,
                        fontFamily: FontConstant.archivoMedium,
                      ),
                    ),
                  ),
                  SizedBox(height: h * 0.012),
                  Text(
                    item.title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: ColorConstants.black,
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
