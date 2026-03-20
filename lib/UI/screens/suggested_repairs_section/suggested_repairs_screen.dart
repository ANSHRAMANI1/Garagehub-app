import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/UI/screens/home_section_customer/widgets/suggested_repair_card.dart';
import 'package:garage_hub/UI/screens/suggested_repairs_section/suggested_repairs_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class SuggestedRepairsScreen extends GetView<SuggestedRepairsController> {
  const SuggestedRepairsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SuggestedRepairsController>(
      init: SuggestedRepairsController(),
      builder: (SuggestedRepairsController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: AppBar(
            backgroundColor: ColorConstants.backgroundColor,
            surfaceTintColor: Colors.transparent,
            elevation: 6,
            shadowColor: ColorConstants.blackWithAlpha20,
            scrolledUnderElevation: 6,
            leadingWidth: w * 0.12,
            leading: Padding(
              padding: EdgeInsets.only(left: w * 0.035),
              child: CommonBackButton(onTap: Get.back),
            ),
            titleSpacing: 0,
            title: Text(
              AppConstants.suggestedRepairs.tr,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: ColorConstants.black,
                fontFamily: FontConstant.archivoMedium,
              ),
            ),
          ),
          body: ListView(
            padding: EdgeInsets.fromLTRB(
              w * 0.06,
              h * 0.02,
              w * 0.06,
              h * 0.04,
            ),
            children: [
              Text(
                AppConstants.serviceHistoryTitle.tr,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ColorConstants.black,
                  fontFamily: FontConstant.archivoBold,
                ),
              ),
              SizedBox(height: h * 0.014),
              ...controller.repairs
                  .map(
                    (repair) => GestureDetector(
                      onTap: () {
                        final jobCard =
                            controller.buildJobCardFromRepair(repair);
                        Get.toNamed(
                          RoutesConstants.jobCardDetailsScreen,
                          arguments: <String, dynamic>{
                            'jobCard': jobCard,
                            'isCustomerView': true,
                          },
                        );
                      },
                      child: SuggestedRepairCardWidget(
                        jobId: repair.jobId,
                        status: repair.status,
                        title: repair.title,
                        description: repair.description,
                        showApproveAction: false,
                      ),
                    ),
                  )
                  .toList(),
            ],
          ),
        );
      },
    );
  }
}
