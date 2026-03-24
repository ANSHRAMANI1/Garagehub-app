import 'package:get/get.dart';

import 'permission_controller.dart';

class PermissionBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<PermissionController>()) {
      Get.put<PermissionController>(PermissionController(), permanent: true);
    }
  }
}
