import 'dart:developer';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:garage_hub/infrastructure/services/notification_navigation_service.dart';


/// Global flags for notification handling
bool isMainAppRunning = false;
bool hasProcessedNotificationInForeground = false;
String? lastProcessedNotificationId;

/// Notification Service - Handles all AwesomeNotifications logic
class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  /// Setup notification listeners
  void setupListeners() {
    log('🔔 Setting up AwesomeNotifications listeners...');
    AwesomeNotifications().setListeners(
      onActionReceivedMethod: onNotificationActionReceived,
      onNotificationCreatedMethod: onNotificationCreated,
      onNotificationDisplayedMethod: onNotificationDisplayed,
      onDismissActionReceivedMethod: onDismissActionReceived,
    );
    log('✅ AwesomeNotifications listeners configured');
  }

  /// Handle notification action (tap, button press)
  @pragma('vm:entry-point')
  static Future<void> onNotificationActionReceived(ReceivedAction receivedAction) async {
    log("🔔🔔🔔 onNotificationActionReceived CALLED 🔔🔔🔔");
    log("🔔 Button: ${receivedAction.buttonKeyPressed}");
    log("🔔 Payload: ${receivedAction.payload}");
    log("🔔 Payload keys: ${receivedAction.payload?.keys.toList()}");
    log("🔔 isMainAppRunning: $isMainAppRunning");

    // Prevent duplicate processing
    final notificationId =
        receivedAction.payload?['notificationId']?.toString() ??
        '${receivedAction.id}_${receivedAction.buttonKeyPressed}';
    if (lastProcessedNotificationId == notificationId) {
      log("🚫 Duplicate notification detected - ignoring");
      return;
    }
    lastProcessedNotificationId = notificationId;
    log("✅ Processing notification: $notificationId");

    await NotificationNavigationService.instance.openNotification(
      referenceId: receivedAction.payload?['referenceId']?.toString() ?? '',
      referenceType: receivedAction.payload?['referenceType']?.toString() ?? '',
      notificationId: receivedAction.payload?['notificationId']?.toString() ?? '',
    );
  }


  /// Notification created callback
  @pragma('vm:entry-point')
  static Future<void> onNotificationCreated(ReceivedNotification notification) async {
    log("📨 Created: ${notification.id}");
  }

  /// Notification displayed callback
  @pragma('vm:entry-point')
  static Future<void> onNotificationDisplayed(ReceivedNotification notification) async {
    log("📱 Displayed: ${notification.id}");
  }

  /// Notification dismissed callback
  @pragma('vm:entry-point')
  static Future<void> onDismissActionReceived(ReceivedAction receivedAction) async {
    log("❌ Dismissed: ${receivedAction.id}");
  }
}
