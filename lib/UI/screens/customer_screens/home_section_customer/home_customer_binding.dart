import 'package:get/get.dart';

import 'home_controller_customer.dart';

class HomeCustomerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeCustomerController>(() => HomeCustomerController());
  }
}
