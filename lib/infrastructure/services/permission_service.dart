import 'package:permission_handler/permission_handler.dart';
import 'dart:developer';

/// Service to handle app permissions (microphone, camera, etc.)
class PermissionService {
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

  /// Open app settings
  static Future<bool> open() async {
    log("⚙️ Opening app settings...");
    return await openAppSettings();
  }
}
