import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

Future<void> requestLocationPermission(BuildContext context) async {
  var status = await Permission.location.request();

  if (status == PermissionStatus.granted) {
    // Location permission is granted, you can now proceed with location-related tasks.
    if (kDebugMode) {
      debugPrint('Location permission granted');
    }
  } else {
    openAppSettings().then((value) {
    });
    // Location permission is denied. You may want to show a message to the user.
    if (kDebugMode) {
      debugPrint('Location permission denied');
    }
  }
}