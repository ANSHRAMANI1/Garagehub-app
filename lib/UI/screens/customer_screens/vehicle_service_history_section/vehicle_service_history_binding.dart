import 'package:garage_hub/UI/screens/customer_screens/vehicle_service_history_section/vehicle_service_history_controller.dart';
import 'package:get/get.dart';

class VehicleServiceHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VehicleServiceHistoryController>(
      () => VehicleServiceHistoryController(),
    );
  }
}
