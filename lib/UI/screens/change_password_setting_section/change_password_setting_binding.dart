import 'package:get/get.dart';

import 'change_password_setting_controller.dart';

class ChangePasswordSettingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ChangePasswordSettingController>(
      () => ChangePasswordSettingController(),
    );
  }
}
