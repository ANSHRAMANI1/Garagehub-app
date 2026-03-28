import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/models/job_card.dart';
import 'package:garage_hub/infrastructure/services/job_card_service.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../home_section_mechanic/home_controller_mechanic.dart';

class UploadImageToJobController extends HomeController {
  final ImagePicker _imagePicker = ImagePicker();
  final JobCardService _jobCardService = JobCardService();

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
      Get.snackbar(
        AppConstants.cameraErrorTitle,
        AppConstants.cameraUnavailableText,
      );
    }
  }

  @override
  Future<void> onImageCaptured(JobCard jobCard, XFile image) async {
    log('Captured image for ${jobCard.jobId}: ${image.path}');
    if (jobCard.recordId.trim().isEmpty) {
      Get.snackbar(
        AppConstants.uploadFailedTitle,
        AppConstants.jobCardRecordNotFoundText,
      );
      return;
    }
    _showUploadLoader();
    try {
      await _jobCardService.addJobCardImage(jobCard.recordId, image);
      if (Get.isDialogOpen == true) {
        Get.back<void>();
      }
      Get.snackbar(
        AppConstants.uploadedTitle,
        '${AppConstants.imageAddedToJobTextPrefix}${jobCard.jobId}.',
      );
      await refreshData();
      final JobCard updatedJobCard = jobCards.firstWhere(
        (JobCard card) => card.recordId == jobCard.recordId,
        orElse: () => jobCard,
      );
      Get.toNamed(
        RoutesConstants.jobCardDetailsScreen,
        arguments: updatedJobCard,
      );
    } catch (error) {
      if (Get.isDialogOpen == true) {
        Get.back<void>();
      }
      log('Error uploading image for ${jobCard.jobId}: $error');
      Get.snackbar(
        AppConstants.uploadFailedTitle,
        AppConstants.unableToAddImageToJobCardText,
      );
    }
  }

  void _showUploadLoader() {
    Get.dialog<void>(
      PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: ColorConstants.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: const Row(
            children: <Widget>[
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              SizedBox(width: 16),
              Expanded(child: Text(AppConstants.uploadImageLoadingText)),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }
}
