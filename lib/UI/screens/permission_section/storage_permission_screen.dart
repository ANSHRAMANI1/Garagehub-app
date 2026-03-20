import 'package:flutter/material.dart';
import 'package:garage_hub/UI/screens/permission_section/permission_step_screen.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:get/get.dart';

class StoragePermissionScreen extends StatelessWidget {
  const StoragePermissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PermissionStepScreen(
      permission: 'storage',
      title: AppConstants.storageText.tr,
      description: AppConstants.storagePermissionDesc.tr,
    );
  }
}
