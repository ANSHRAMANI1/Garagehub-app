import 'package:get/get.dart';
import 'package:garage_hub/UI/screens/receptionist_screens/dropdown_settings_section/dropdown_settings_controller.dart';

class DropdownSettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<DropdownSettingsController>(DropdownSettingsController());
  }
}
