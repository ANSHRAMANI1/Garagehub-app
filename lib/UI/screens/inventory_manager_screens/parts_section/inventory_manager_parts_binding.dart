import 'package:get/get.dart';

import 'inventory_manager_parts_controller.dart';

class InventoryManagerPartsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InventoryManagerPartsController>(
      () => InventoryManagerPartsController(),
    );
  }
}
