import 'package:get/get.dart';
import 'package:garage_hub/UI/screens/home_section_customer/home_controller_customer.dart';

class HomeCustomerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeCustomerController>(() => HomeCustomerController());
  }
}
