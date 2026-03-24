import 'package:garage_hub/UI/screens/common_screens/status_timeline_section/status_timeline_controller.dart';
import 'package:get/get.dart';

class StatusTimelineBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StatusTimelineController>(() => StatusTimelineController());
  }
}
