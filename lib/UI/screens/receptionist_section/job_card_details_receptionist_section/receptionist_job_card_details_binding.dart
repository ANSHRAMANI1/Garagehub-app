import 'package:get/get.dart';
import 'receptionist_job_card_details_controller.dart';

class ReceptionistJobCardDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<ReceptionistJobCardDetailsController>(
      ReceptionistJobCardDetailsController(),
    );
  }
}
