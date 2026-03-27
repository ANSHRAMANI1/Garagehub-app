import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/services/notification_navigation_service.dart';
import 'package:garage_hub/infrastructure/shared/shared_preference_service.dart';

/// FCM Service - Handles all Firebase Cloud Messaging logic
class FCMService {
  static final FCMService instance = FCMService._();
  FCMService._();

  /// Initialize FCM with background and foreground handlers
  Future<void> initialize() async {
    try {
      log("🚀 FCM Service initialization started");

      // Set background message handler
      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );

      final messaging = FirebaseMessaging.instance;

      // Request permissions
      NotificationSettings settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        criticalAlert: true,
      );

      log('✅ FCM Permission: ${settings.authorizationStatus}');

      // Get FCM token
      String? token = await messaging.getToken();
      log('✅ FCM Device Token: $token');
      if (token != null && token.trim().isNotEmpty) {
        await _persistToken(token);
      }

      FirebaseMessaging.instance.onTokenRefresh.listen((String freshToken) async {
        log('🔄 FCM token refreshed');
        log('✅ Refreshed FCM Device Token: $freshToken');
        await _persistToken(freshToken);
      });

      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle initial message (app opened from notification)
      _handleInitialMessage();

      // Handle notification tap when app is in background
      _setupMessageOpenedHandler();

      log("✅ FCM Service initialized successfully");
    } catch (e, stack) {
      log("❌ FCM initialization error: $e");
      log(stack.toString());
    }
  }

  Future<void> syncCurrentUserToken() async {
    final String? token = await FirebaseMessaging.instance.getToken();
    if (token == null || token.trim().isEmpty) {
      log('⚠️ FCM token unavailable for current user sync');
      return;
    }
    log('✅ Syncing current user FCM token: $token');
    await _persistToken(token);
  }

  Future<void> _persistToken(String token) async {
    final String trimmedToken = token.trim();
    if (trimmedToken.isEmpty) {
      return;
    }

    log('📲 Persisting FCM token to local storage / Firestore: $trimmedToken');

    await SharedPreferenceService.saveFCMToken(trimmedToken);

    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return;
    }

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set(
      <String, dynamic>{
        'uid': user.uid,
        'fcmToken': trimmedToken,
        'fcmTokens': FieldValue.arrayUnion(<String>[trimmedToken]),
        'lastTokenUpdatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    log('📩 Foreground FCM message received: ${message.data}');
    final String title = message.notification?.title ??
        message.data['title']?.toString() ??
        'Garage Hub';
    final String body = message.notification?.body ??
        message.data['body']?.toString() ??
        'You have a new update.';
    final String type = message.data['type']?.toString() ?? '';

    if (type == 'incoming_call') {
      final Map<String, dynamic>? callData = extractCallData(message);
      if (callData != null) {
        await showIncomingCallNotification(callData);
      }
      return;
    }

    final int notificationId =
        DateTime.now().millisecondsSinceEpoch.remainder(100000);
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: notificationId,
        channelKey: 'job_updates',
        title: title,
        body: body,
        notificationLayout: NotificationLayout.Default,
        payload: <String, String>{
          'type': type,
          'referenceId': message.data['referenceId']?.toString() ?? '',
          'referenceType': message.data['referenceType']?.toString() ?? '',
          'notificationId': message.data['notificationId']?.toString() ?? '',
        },
      ),
    );
  }

  /// Create missed call notification
  /// Handle initial message when app is opened from notification
  Future<void> _handleInitialMessage() async {
    final messaging = FirebaseMessaging.instance;
    RemoteMessage? initialMessage = await messaging.getInitialMessage();

    if (initialMessage != null) {
      log('🚀 App opened from notification');
      await _openNotificationTarget(initialMessage);
    }
  }

  /// Setup handler for when notification is tapped (app in background)
  void _setupMessageOpenedHandler() {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      log('📱📱📱 FCM NOTIFICATION TAPPED 📱📱📱');
      log('📱 Message data: ${message.data}');
      await _openNotificationTarget(message);
    });
  }

  Future<void> _openNotificationTarget(RemoteMessage message) async {
    final String type = message.data['type']?.toString() ?? '';
    if (type == 'incoming_call') {
      final Map<String, dynamic>? callData = extractCallData(message);
      if (callData != null &&
          callData['redirection_type'] == 'incoming_call') {
        return;
      }
    }

    await NotificationNavigationService.instance.openNotification(
      referenceId: message.data['referenceId']?.toString() ?? '',
      referenceType: message.data['referenceType']?.toString() ?? '',
      notificationId: message.data['notificationId']?.toString() ?? '',
    );
  }

  /// Extract and decode call data from FCM message
  Map<String, dynamic>? extractCallData(RemoteMessage message) {
    try {
      Map<String, dynamic>? data;

      if (message.data.containsKey('data')) {
        final dataField = message.data['data'];
        if (dataField is Map) {
          data = Map<String, dynamic>.from(dataField);
        } else if (dataField is String) {
          data = Map<String, dynamic>.from(jsonDecode(dataField));
        }
      } else {
        data = Map<String, dynamic>.from(message.data);
      }

      if (data == null) return null;

      final redirectionType = data['redirection_type'];
      final redirectionId = data['redirection_id'];

      log("📦 Redirection Type: $redirectionType");
      log("📦 Redirection ID (length): ${redirectionId?.toString().length}");

      if (redirectionType == 'incoming_call' && redirectionId != null) {
        try {
          // Decode from base64
          final base64String = redirectionId.toString();
          final decodedBytes = base64Decode(base64String);
          final decodedString = utf8.decode(decodedBytes);
          final decodedMap = jsonDecode(decodedString);

          log("✅ Decoded successfully");
          log("✅ Token length: ${decodedMap['token']?.toString().length}");
          log("✅ Channel: ${decodedMap['channel_name']}");

          return {
            'redirection_type': redirectionType,
            'caller_id': decodedMap['caller_id'] ?? '',
            'caller_name': decodedMap['caller_name'] ?? 'Unknown',
            'caller_image': decodedMap['caller_image'] ?? '',
            'call_type': decodedMap['call_type'] ?? 'audio',
            'channel_name': decodedMap['channel_name'] ?? '',
            'token': decodedMap['token'] ?? '',
          };
        } catch (e, stackTrace) {
          log("❌ Decode error: $e");
          log("Stack: $stackTrace");
          return null;
        }
      }

      return {
        'redirection_type': redirectionType,
        'redirection_id': redirectionId,
      };
    } catch (e, stackTrace) {
      log("❌ Extract data error: $e");
      log("Stack: $stackTrace");
      return null;
    }
  }

  /// Show incoming call notification
  Future<void> showIncomingCallNotification(Map<String, dynamic> data) async {
    try {
      log("📞 CREATING NOTIFICATION");
      log("📞 Data: $data");

      final callerName = data['caller_name'] ?? 'Unknown';
      final callType = data['call_type'] ?? 'audio';
      final callerId = data['call_id'] ?? '';
      final callerImage = data['caller_image'] ?? '';
      final channelName = data['channel_name'] ?? '';
      final token = data['token'] ?? '';

      if (channelName.isEmpty || token.isEmpty) {
        log("❌ Missing channel or token");
        return;
      }

      final deepLinkUrl = _createCallDeepLink(
        callerId: callerId,
        callerName: callerName,
        callerImage: callerImage,
        callType: callType,
        channelName: channelName,
        token: token,
      );

      log("🔗 Deep link: $deepLinkUrl");

      final notificationId = DateTime.now().millisecondsSinceEpoch.remainder(
        100000,
      );

      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: notificationId,
          channelKey: 'call_channel',
          title: '${callType.toString().toUpperCase()} CALL',
          body: 'Incoming call from $callerName',
          category: NotificationCategory.Call,
          wakeUpScreen: true,
          fullScreenIntent: true,
          autoDismissible: false,
          backgroundColor: Colors.green,
          actionType: ActionType.Default,
          payload: {
            'type': 'incoming_call',
            'call_id': data['call_id'] ?? channelName,
            'call_type': callType,
            'caller_id': callerId,
            'caller_name': callerName,
            'caller_image': callerImage,
            'channel_name': channelName,
            'token': token,
            'deep_link': deepLinkUrl,
          },
        ),
        actionButtons: [
          NotificationActionButton(
            key: 'ACCEPT',
            label: 'Accept',
            color: Colors.green,
            autoDismissible: true,
            actionType: ActionType.Default,
          ),
          NotificationActionButton(
            key: 'REJECT',
            label: 'Reject',
            color: Colors.red,
            autoDismissible: true,
            actionType: ActionType.Default,
          ),
        ],
      );

      log("✅ Notification created: $notificationId");
    } catch (e, stackTrace) {
      log("❌ Notification error: $e");
      log("Stack: $stackTrace");
    }
  }

  /// Create deep link URL for call
  String _createCallDeepLink({
    required String callerId,
    required String callerName,
    required String callerImage,
    required String callType,
    required String channelName,
    required String token,
  }) {
    final encodedCallerId = Uri.encodeComponent(callerId);
    final encodedCallerName = Uri.encodeComponent(callerName);
    final encodedCallerImage = Uri.encodeComponent(callerImage);
    final encodedChannelName = Uri.encodeComponent(channelName);
    final encodedToken = Uri.encodeComponent(token);

    return 'nehoapp://incoming_call?'
        'caller_id=$encodedCallerId&'
        'caller_name=$encodedCallerName&'
        'caller_image=$encodedCallerImage&'
        'call_type=$callType&'
        'channel_name=$encodedChannelName&'
        'token=$encodedToken';
  }
}

/// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: Platform.isAndroid
          ? "AIzaSyC6g6P57l0K-BeCdM7XBHaZNN_rkNVLu0k"
          : "AIzaSyDdCspiBiOYNbILRSwxiJBNbA1iblmvKms",
      appId: Platform.isAndroid
          ? "1:652488492256:android:ffc3286395e8ce0260bc85"
          : "1:652488492256:ios:0a9393ffdae61d7960bc85",
      messagingSenderId: "652488492256",
      projectId: "neho-dating",
      storageBucket: "neho-dating.firebasestorage.app",
    ),
  );

  // Initialize AwesomeNotifications for background handler
  await AwesomeNotifications().initialize(null, [
    NotificationChannel(
      channelKey: 'call_channel',
      channelName: 'Call Notifications',
      channelDescription: 'Notification channel for calls',
      importance: NotificationImportance.Max,
      defaultColor: Color(0xFF9D50DD),
      ledColor: Colors.white,
      playSound: false,
      enableVibration: false,
    ),
    NotificationChannel(
      channelKey: 'missed_call_channel',
      channelName: 'Missed Call Notifications',
      channelDescription: 'Notification channel for missed calls',
      importance: NotificationImportance.High,
      defaultColor: Color(0xFFFF0000),
      ledColor: Colors.white,
    ),
  ]);

  log("📨 BACKGROUND MESSAGE");
  log("📨 Data: ${message.data}");

  final callData = FCMService.instance.extractCallData(message);

  if (callData != null && callData['redirection_type'] == 'incoming_call') {
    await FCMService.instance.showIncomingCallNotification(callData);
  } else if (callData != null && callData['redirection_type'] == 'call_ended') {
    log('📴 BACKGROUND: Call ended notification received $callData');

    // Dismiss all incoming call notifications
    await AwesomeNotifications().dismissAllNotifications();

    // Extract caller info from FCM data
    String callerName = message.data["caller_name"] ?? 'Unknown';
    String conversationId = message.data["call_id"] ?? '';
    String callType = message.data["call_type"] ?? 'audio';

    log('🔍 BACKGROUND: Creating missed call notification');
    log('🔍 conversationId: $conversationId');
    log('🔍 callerName: $callerName');
    log('🔍 callType: $callType');

    // Create missed call notification
    // NOTE: Backend sends data-only FCM (no notification field), so we must create
    // a visible notification here. We use AwesomeNotifications which will trigger
    // the notification service handler when tapped.
    try {
      final notificationTitle = callType == 'video'
          ? "Missed Video Call 📹"
          : "Missed Call 📲";
      final notificationBody = callType == 'video'
          ? 'You missed a video call from $callerName'
          : 'You missed a call from $callerName';

      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
          channelKey: 'missed_call_channel',
          title: notificationTitle,
          body: notificationBody,
          notificationLayout: NotificationLayout.Default,
          category: NotificationCategory.MissedCall,
          actionType: ActionType.Default, // ✅ Makes notification tappable
          payload: {
            'redirection_type': 'chat',
            'conversationId': conversationId,
          },
          wakeUpScreen: true,
        ),
      );
      log(
        '✅ BACKGROUND: Missed call notification created and will trigger NotificationService when tapped',
      );
    } catch (e) {
      log('❌ BACKGROUND: Failed to create notification: $e');
    }
  } else if (callData != null &&
      callData['redirection_type'] == 'call_reject') {
    log('❌ BACKGROUND: Call rejection received');
    log('❌ Call data: $callData');

    // Dismiss all incoming call notifications
    await AwesomeNotifications().dismissAllNotifications();
  }
}
