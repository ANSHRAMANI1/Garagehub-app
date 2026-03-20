import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';

class PermissionDialog extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final Color iconColor;
  final VoidCallback? onAllow;
  final VoidCallback? onSettings;
  final VoidCallback? onCancel;
  final bool showSettings;

  const PermissionDialog({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.mic,
    this.iconColor = Colors.blue,
    this.onAllow,
    this.onSettings,
    this.onCancel,
    this.showSettings = false,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 40,
                color: iconColor,
              ),
            ),
            const SizedBox(height: 20),
            
            // Title
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: 'archivoBold',
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            
            // Message
            Text(
              message,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
                fontFamily: 'archivoRegular',
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            
            // Buttons
            if (!showSettings) ...[
              // Allow button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: PrimaryActionButton(
                  onPressed: onAllow ?? () => Get.back(result: true),
                  height: 50,
                  width: double.infinity,
                  borderRadius: 12,
                  text: 'Allow',
                ),
              ),
              const SizedBox(height: 12),
              // Cancel button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: TextButton(
                  onPressed: onCancel ?? () => Get.back(result: false),
                  child: const Text(
                    'Not Now',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'archivoMedium',
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
            ] else ...[
              // Settings button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: PrimaryActionButton(
                  onPressed: onSettings ?? () => Get.back(result: true),
                  height: 50,
                  width: double.infinity,
                  borderRadius: 12,
                  text: 'Go to Settings',
                ),
              ),
              const SizedBox(height: 12),
              // Cancel button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: TextButton(
                  onPressed: onCancel ?? () => Get.back(result: false),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'archivoMedium',
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
