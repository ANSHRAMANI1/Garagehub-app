import 'dart:developer';

import 'package:garage_hub/UI/screens/home_section_mechanic/home_controller_mechanic.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class UploadImageToJobController extends HomeController {
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void onScanTap() {}

  @override
  Future<void> onJobCardTap(JobCard jobCard) async {
    await captureImageForJob(jobCard);
  }

  @override
  void onAddTap() {}

  @override
  void onHomeTap() {
    Get.offNamed(RoutesConstants.homeScreen);
  }

  @override
  Future<void> captureImageForJob(JobCard jobCard) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (image == null) {
        return;
      }

      await onImageCaptured(jobCard, image);
    } catch (error) {
      log('Error capturing image for ${jobCard.jobId}: $error');
      Get.snackbar('Camera error', 'Unable to open camera right now.');
    }
  }

  @override
  Future<void> onImageCaptured(JobCard jobCard, XFile image) async {
    log('Captured image for ${jobCard.jobId}: ${image.path}');
    // TODO: Add your image processing callback here.
    Get.snackbar('Image captured', 'Captured image for ${jobCard.jobId}.');
  }
}
