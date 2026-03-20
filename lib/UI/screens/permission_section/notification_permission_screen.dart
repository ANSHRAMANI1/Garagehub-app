import 'package:flutter/material.dart';
import 'package:garage_hub/UI/screens/permission_section/permission_step_screen.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:get/get.dart';

class NotificationPermissionScreen extends StatelessWidget {
  const NotificationPermissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PermissionStepScreen(
      permission: 'notification',
      title: AppConstants.notificationText.tr,
      description: AppConstants.notificationPermissionDesc.tr,
    );
  }
}
