import 'package:get/get.dart';

import '../home_section_receptionist/home_receptionist_controller.dart';
import 'create_customer_controller.dart';

class CreateCustomerBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<HomeReceptionistController>()) {
      Get.put<HomeReceptionistController>(HomeReceptionistController());
    }
    Get.put<CreateCustomerController>(CreateCustomerController());
  }
}
