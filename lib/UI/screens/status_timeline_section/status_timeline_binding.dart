import 'package:get/get.dart';
import 'package:garage_hub/UI/screens/status_timeline_section/status_timeline_controller.dart';

class StatusTimelineBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StatusTimelineController>(() => StatusTimelineController());
  }
}
