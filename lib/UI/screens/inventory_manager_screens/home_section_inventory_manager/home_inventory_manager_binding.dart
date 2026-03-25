import 'package:get/get.dart';

import 'home_inventory_manager_controller.dart';

class InventoryManagerHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InventoryManagerHomeController>(
      () => InventoryManagerHomeController(),
    );
  }
}
