import 'package:get/get.dart';
import 'package:garage_hub/UI/screens/vehicle_service_history_section/vehicle_service_history_controller.dart';

class VehicleServiceHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VehicleServiceHistoryController>(
      () => VehicleServiceHistoryController(),
    );
  }
}
