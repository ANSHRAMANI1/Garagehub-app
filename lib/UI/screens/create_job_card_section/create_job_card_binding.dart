import 'package:get/get.dart';
import 'create_job_card_controller.dart';

class CreateJobCardBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<CreateJobCardController>(CreateJobCardController());
  }
}
