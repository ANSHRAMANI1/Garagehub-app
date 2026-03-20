import 'package:get/get.dart';
import 'package:garage_hub/UI/screens/home_section_mechanic/home_controller_mechanic.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
  }
}
