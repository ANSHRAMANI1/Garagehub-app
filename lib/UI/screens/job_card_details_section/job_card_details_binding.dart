import 'package:get/get.dart';
import 'package:garage_hub/UI/screens/job_card_details_section/job_card_details_controller.dart';

class JobCardDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<JobCardDetailsController>(() => JobCardDetailsController());
  }
}
