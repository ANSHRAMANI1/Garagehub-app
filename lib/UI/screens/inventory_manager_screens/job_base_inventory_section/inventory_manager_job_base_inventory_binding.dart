import 'package:get/get.dart';

import 'inventory_manager_job_base_inventory_controller.dart';

class InventoryManagerJobBaseInventoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InventoryManagerJobBaseInventoryController>(
      () => InventoryManagerJobBaseInventoryController(),
    );
  }
}
