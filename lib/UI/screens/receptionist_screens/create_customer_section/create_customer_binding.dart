import 'package:get/get.dart';

import 'create_customer_controller.dart';

class CreateCustomerBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<CreateCustomerController>(CreateCustomerController());
  }
}
