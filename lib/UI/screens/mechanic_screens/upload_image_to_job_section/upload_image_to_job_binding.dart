import 'package:get/get.dart';

import 'upload_image_to_job_controller.dart';

class UploadImageToJobBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UploadImageToJobController>(() => UploadImageToJobController());
  }
}
