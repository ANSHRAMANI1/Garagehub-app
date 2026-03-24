import 'package:garage_hub/UI/screens/customer_screens/suggested_repairs_section/suggested_repairs_controller.dart';
import 'package:get/get.dart';

class SuggestedRepairsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SuggestedRepairsController>(
      () => SuggestedRepairsController(),
    );
  }
}
