import 'package:get/get.dart';

import 'inventory_manager_purchase_orders_controller.dart';

class InventoryManagerPurchaseOrdersBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InventoryManagerPurchaseOrdersController>(
      () => InventoryManagerPurchaseOrdersController(),
    );
  }
}
