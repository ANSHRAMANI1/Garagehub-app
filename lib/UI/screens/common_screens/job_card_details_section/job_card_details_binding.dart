import 'package:get/get.dart';

import 'job_card_details_controller.dart';

class JobCardDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<JobCardDetailsController>(() => JobCardDetailsController());
  }
}
