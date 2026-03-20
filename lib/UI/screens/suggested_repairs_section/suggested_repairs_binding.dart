import 'package:get/get.dart';
import 'package:garage_hub/UI/screens/suggested_repairs_section/suggested_repairs_controller.dart';

class SuggestedRepairsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SuggestedRepairsController>(
      () => SuggestedRepairsController(),
    );
  }
}
