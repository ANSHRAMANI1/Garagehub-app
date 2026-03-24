import 'package:get/get.dart';

import 'billing_estimate_details_controller.dart';

class BillingEstimateDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<BillingEstimateDetailsController>(
      BillingEstimateDetailsController(),
    );
  }
}
