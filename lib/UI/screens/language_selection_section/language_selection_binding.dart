import 'package:get/get.dart';
import 'language_selection_controller.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// LANGUAGE SELECTION BINDING
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class LanguageSelectionBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(LanguageSelectionController());
  }
}
