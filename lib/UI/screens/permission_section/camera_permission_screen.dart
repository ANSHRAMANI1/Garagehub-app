import 'package:flutter/material.dart';
import 'package:garage_hub/UI/screens/permission_section/permission_step_screen.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:get/get.dart';

class CameraPermissionScreen extends StatelessWidget {
  const CameraPermissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PermissionStepScreen(
      permission: 'camera',
      title: AppConstants.cameraText.tr,
      description: AppConstants.cameraPermissionDesc.tr,
    );
  }
}
