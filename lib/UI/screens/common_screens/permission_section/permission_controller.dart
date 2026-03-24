import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/services/auth_service.dart';
import 'package:garage_hub/infrastructure/services/permission_service.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionController extends GetxController {
  static const List<String> permissionOrder = <String>[
    'camera',
    'notification',
    'storage',
  ];

  final Set<String> skippedPermissions = <String>{};
  bool isRequestingPermission = false;

  String get currentRoute => Get.currentRoute;

  @override
  void onInit() {
    super.onInit();
    _loadSkippedPermissions();
  }

  Future<void> _loadSkippedPermissions() async {
    final Set<String> stored = await PermissionService.getSkippedPermissions();
    skippedPermissions
      ..clear()
      ..addAll(stored);
    update();
  }

  String get currentPermission {
    switch (currentRoute) {
      case RoutesConstants.notificationPermissionScreen:
        return 'notification';
      case RoutesConstants.storagePermissionScreen:
        return 'storage';
      case RoutesConstants.cameraPermissionScreen:
      default:
        return 'camera';
    }
  }

  int get currentStepIndex => permissionOrder.indexOf(currentPermission);

  Future<void> requestCurrentPermission() async {
    if (isRequestingPermission) return;

    try {
      isRequestingPermission = true;
      update();

      final bool granted = await _requestPermission(currentPermission);
      if (granted) {
        skippedPermissions.remove(currentPermission);
        await PermissionService.saveSkippedPermissions(skippedPermissions);
        await _moveToNextPermission();
      }
    } catch (e) {
      log('Error requesting permission: $e');
      Get.snackbar(
        AppConstants.somethingWentWrong.tr,
        'Failed to request permission. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isRequestingPermission = false;
      update();
    }
  }

  Future<void> skipCurrentPermission() async {
    skippedPermissions.add(currentPermission);
    await PermissionService.saveSkippedPermissions(skippedPermissions);
    await _moveToNextPermission();
  }

  Future<void> _moveToNextPermission() async {
    final List<String> neededPermissions =
        await PermissionService.getNeededPermissions();

    final String? nextPermission = permissionOrder.skip(currentStepIndex + 1).cast<String?>().firstWhere(
      (String? permission) =>
          permission != null &&
          neededPermissions.contains(permission) &&
          !skippedPermissions.contains(permission),
      orElse: () => null,
    );

    if (nextPermission == null) {
      skippedPermissions.clear();
      await AuthService.to.navigateToHome();
      return;
    }

    Get.offNamed(_routeForPermission(nextPermission));
  }

  Future<bool> _requestPermission(String permission) async {
    switch (permission) {
      case 'camera':
        final PermissionStatus status = await PermissionService.requestCamera();
        if (status.isGranted) return true;
        if (status.isPermanentlyDenied) {
          _showPermanentlyDeniedDialog('camera');
        } else {
          _showPermissionDeniedDialog();
        }
        return false;
      case 'notification':
        final bool granted = await PermissionService.requestNotification();
        if (!granted) {
          _showPermissionDeniedDialog();
        }
        return granted;
      case 'storage':
        final PermissionStatus status = await PermissionService.requestStorage();
        if (status.isGranted) return true;
        if (status.isPermanentlyDenied) {
          _showPermanentlyDeniedDialog('storage');
        } else {
          _showPermissionDeniedDialog();
        }
        return false;
      default:
        return false;
    }
  }

  void _showPermissionDeniedDialog() {
    Get.dialog(
      AlertDialog(
        title: Text(AppConstants.permissionDeniedTitle.tr),
        content: Text(AppConstants.permissionDeniedDesc.tr),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Get.back();
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              await PermissionService.open();
            },
            child: Text(AppConstants.openSettingsText.tr),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void _showPermanentlyDeniedDialog(String permission) {
    String permissionTitle = permission == 'camera' ? 'Camera' : 'Storage';
    String permissionDesc = permission == 'camera' 
        ? 'Camera permission was permanently denied. To use camera features, please enable it in settings.'
        : 'Storage permission was permanently denied. To access gallery and save files, please enable it in settings.';
    
    Get.dialog(
      AlertDialog(
        title: Text('$permissionTitle Permission Required'),
        content: Text(permissionDesc),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Get.back();
              skipCurrentPermission();
            },
            child: const Text('Skip'),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              await PermissionService.open();
            },
            child: Text(AppConstants.openSettingsText.tr),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  String _routeForPermission(String permission) {
    switch (permission) {
      case 'camera':
        return RoutesConstants.cameraPermissionScreen;
      case 'notification':
        return RoutesConstants.notificationPermissionScreen;
      case 'storage':
        return RoutesConstants.storagePermissionScreen;
      default:
        return RoutesConstants.homeScreen;
    }
  }
}
