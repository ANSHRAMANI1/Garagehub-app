import 'dart:developer';
import 'dart:io';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:garage_hub/infrastructure/commons/constants/storage_constants.dart';
import 'package:garage_hub/infrastructure/shared/shared_preference_service.dart';
/// Service to handle app permissions (microphone, camera, storage, notifications)
class PermissionService {
  static const String _permissionSeparator = ',';

  /// Check if microphone permission is granted
  static Future<bool> hasMicrophonePermission() async {
    final status = await Permission.microphone.status;
    return status.isGranted;
  }

  /// Check if camera permission is granted
  static Future<bool> hasCameraPermission() async {
    final status = await Permission.camera.status;
    return status.isGranted;
  }

  /// Request microphone permission
  static Future<PermissionStatus> requestMicrophone() async {
    log("📢 Requesting microphone permission...");
    final status = await Permission.microphone.request();
    log("   Result: $status");
    return status;
  }

  /// Request camera permission
  static Future<PermissionStatus> requestCamera() async {
    log("📷 Requesting camera permission...");
    final status = await Permission.camera.request();
    log("   Result: $status");
    return status;
  }

  /// Request both microphone and camera permissions
  static Future<Map<Permission, PermissionStatus>> requestCameraAndMicrophone() async {
    log("📷📢 Requesting camera and microphone permissions...");
    final statuses = await [
      Permission.camera,
      Permission.microphone,
    ].request();
    log("   Results: $statuses");
    return statuses;
  }

  /// Check if permission is permanently denied
  static Future<bool> isMicrophonePermanentlyDenied() async {
    final status = await Permission.microphone.status;
    return status.isPermanentlyDenied;
  }

  /// Check if camera permission is permanently denied
  static Future<bool> isCameraPermanentlyDenied() async {
    final status = await Permission.camera.status;
    return status.isPermanentlyDenied;
  }

  /// Check if storage permission is granted
  static Future<bool> hasStoragePermission() async {
    if (kIsWeb) {
      final PermissionStatus storageStatus = await Permission.storage.status;
      return storageStatus.isGranted;
    }

    if (Platform.isIOS) {
      final PermissionStatus photosStatus = await Permission.photos.status;
      return photosStatus.isGranted || photosStatus.isLimited;
    }

    final PermissionStatus photosStatus = await Permission.photos.status;
    final PermissionStatus videosStatus = await Permission.videos.status;

    if (photosStatus.isGranted && videosStatus.isGranted) {
      return true;
    }

    final PermissionStatus storageStatus = await Permission.storage.status;
    return storageStatus.isGranted;
  }

  /// Request storage permission
  static Future<PermissionStatus> requestStorage() async {
    log("💾 Requesting storage permission...");
    if (kIsWeb) {
      final PermissionStatus status = await Permission.storage.request();
      log("   Result: $status");
      return status;
    }

    if (Platform.isIOS) {
      final PermissionStatus status = await Permission.photos.request();
      log("   Result: $status");
      return status;
    }

    final Map<Permission, PermissionStatus> mediaStatuses =
        await <Permission>[
      Permission.photos,
      Permission.videos,
    ].request();

    final PermissionStatus photoStatus =
        mediaStatuses[Permission.photos] ?? PermissionStatus.denied;
    final PermissionStatus videoStatus =
        mediaStatuses[Permission.videos] ?? PermissionStatus.denied;

    log("   Photos Result: $photoStatus");
    log("   Videos Result: $videoStatus");

    if (photoStatus.isGranted && videoStatus.isGranted) {
      return PermissionStatus.granted;
    }

    final PermissionStatus legacyStorageStatus = await Permission.storage.request();
    log("   Legacy Storage Result: $legacyStorageStatus");
    return legacyStorageStatus;
  }

  /// Check if storage permission is permanently denied
  static Future<bool> isStoragePermanentlyDenied() async {
    if (kIsWeb) {
      final PermissionStatus status = await Permission.storage.status;
      return status.isPermanentlyDenied;
    }

    if (Platform.isIOS) {
      final PermissionStatus status = await Permission.photos.status;
      return status.isPermanentlyDenied;
    }

    final PermissionStatus photosStatus = await Permission.photos.status;
    final PermissionStatus videosStatus = await Permission.videos.status;
    final PermissionStatus storageStatus = await Permission.storage.status;

    return photosStatus.isPermanentlyDenied ||
        videosStatus.isPermanentlyDenied ||
        storageStatus.isPermanentlyDenied;
  }

  /// Check if notification permission is granted
  static Future<bool> hasNotificationPermission() async {
    final status = await AwesomeNotifications().isNotificationAllowed();
    return status;
  }

  /// Request notification permission
  static Future<bool> requestNotification() async {
    log("🔔 Requesting notification permission...");
    final status = await AwesomeNotifications().requestPermissionToSendNotifications();
    log("   Result: $status");
    return status;
  }

  /// Check all required permissions for the app
  static Future<Map<String, bool>> checkAllPermissions() async {
    return {
      'camera': await hasCameraPermission(),
      'storage': await hasStoragePermission(),
      'notification': await hasNotificationPermission(),
    };
  }

  /// Get permissions that need to be requested
  static Future<List<String>> getNeededPermissions() async {
    if (kIsWeb) {
      return <String>[];
    }

    final permissions = await checkAllPermissions();
    final needed = <String>[];
    
    if (!permissions['camera']!) needed.add('camera');
    if (!permissions['notification']!) needed.add('notification');
    if (!permissions['storage']!) needed.add('storage');

    final Set<String> skipped = await getSkippedPermissions();
    return needed.where((String permission) => !skipped.contains(permission)).toList();
  }

  static Future<Set<String>> getSkippedPermissions() async {
    final String? raw = await SharedPreferenceService.getStringValue(
      StorageConstants.skippedPermissions,
    );
    if (raw == null || raw.trim().isEmpty) {
      return <String>{};
    }
    return raw
        .split(_permissionSeparator)
        .map((String value) => value.trim())
        .where((String value) => value.isNotEmpty)
        .toSet();
  }

  static Future<void> saveSkippedPermissions(Set<String> permissions) async {
    final String raw = permissions.join(_permissionSeparator);
    await SharedPreferenceService.saveStringValue(
      StorageConstants.skippedPermissions,
      raw,
    );
  }

  /// Open app settings
  static Future<bool> open() async {
    log("⚙️ Opening app settings...");
    return await openAppSettings();
  }
}
