import 'package:flutter/material.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
import 'package:garage_hub/UI/screens/customer_screens/home_section_customer/widgets/suggested_repair_card.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

import 'suggested_repairs_controller.dart';

class SuggestedRepairsScreen extends GetView<SuggestedRepairsController> {
  const SuggestedRepairsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SuggestedRepairsController>(
      init: SuggestedRepairsController(),
      builder: (SuggestedRepairsController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: CommonAppBar(
            title: AppConstants.suggestedRepairs.tr,
            onBack: Get.back,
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
              ...controller.repairs.map(
                (repair) => GestureDetector(
                  onTap: () {
                    final jobCard = controller.buildJobCardFromRepair(repair);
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
              ),
            ],
          ),
        );
      },
    );
  }
}
