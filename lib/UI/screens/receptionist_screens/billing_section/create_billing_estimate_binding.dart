import 'package:get/get.dart';

import 'create_billing_estimate_controller.dart';

class CreateBillingEstimateBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<CreateBillingEstimateController>(CreateBillingEstimateController());
  }
}
