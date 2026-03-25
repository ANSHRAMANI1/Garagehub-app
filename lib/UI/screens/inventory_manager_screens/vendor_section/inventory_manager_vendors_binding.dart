import 'package:get/get.dart';

import 'inventory_manager_vendors_controller.dart';

class InventoryManagerVendorsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InventoryManagerVendorsController>(
      () => InventoryManagerVendorsController(),
    );
  }
}
