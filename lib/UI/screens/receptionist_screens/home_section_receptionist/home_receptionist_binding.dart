import 'package:get/get.dart';
import 'home_receptionist_controller.dart';

class HomeReceptionistBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<HomeReceptionistController>(HomeReceptionistController());
  }
}
