import 'package:get/get.dart';
import 'package:garage_hub/UI/screens/upload_image_to_job_section/upload_image_to_job_controller.dart';

class UploadImageToJobBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UploadImageToJobController>(() => UploadImageToJobController());
  }
}
