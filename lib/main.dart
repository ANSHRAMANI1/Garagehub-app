import 'dart:developer';
import 'dart:io';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/neho_app_theme.dart';
import 'package:garage_hub/UI/commons/behaviour/behaviour.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_pages.dart';
import 'package:garage_hub/infrastructure/commons/constants/storage_constants.dart';
import 'package:garage_hub/infrastructure/lang/translation_service.dart';
// ✅ Import new services
import 'package:garage_hub/infrastructure/services/fcm_service.dart';
import 'package:garage_hub/infrastructure/services/notification_service.dart';
import 'package:garage_hub/infrastructure/shared/network/no_internet_view.dart';
import 'package:garage_hub/infrastructure/shared/shared_preference_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

import 'package:flutter/services.dart';


void main() async {
  debugPrint("🚀🚀🚀 MAIN FUNCTION STARTED 🚀🚀🚀");
  isMainAppRunning = true;
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  try {
    // Initialize Firebase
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
    log("✅ Firebase Initialized");

    // Initialize FCM Service
    await FCMService.instance.initialize();
    log("✅ FCM Service Initialized");

    // Initialize Awesome Notifications
    await AwesomeNotifications().initialize(null, [
      NotificationChannel(
        channelKey: 'call_channel',
        channelName: 'Call Notifications',
        channelDescription: 'Incoming call notifications',
        defaultColor: Colors.green,
        ledColor: Colors.white,
        importance: NotificationImportance.Max,
        channelShowBadge: true,
        locked: true,
        defaultRingtoneType: DefaultRingtoneType.Ringtone,
        enableVibration: true,
        enableLights: true,
        criticalAlerts: true,
      ),
      NotificationChannel(
        channelKey: 'missed_call_channel',
        channelName: 'Missed Call Notifications',
        channelDescription: 'Notification channel for missed calls',
        importance: NotificationImportance.High,
        defaultColor: Color(0xFFFF0000),
        ledColor: Colors.white,
      ),
    ], debug: true);

    await AwesomeNotifications().isNotificationAllowed().then((isAllowed) {
      if (!isAllowed) {
        AwesomeNotifications().requestPermissionToSendNotifications();
      }
    });

    // Setup Notification Listeners
    NotificationService.instance.setupListeners();
    log("✅ Notification Service Configured");







 
  } catch (e, stack) {
    log("❌ Critical Initialization Error: $e");
    log(stack.toString());
  }

  HttpOverrides.global = MyHttpOverrides();

  // Load theme preference
  int themeNoIndex = 0;
  try {
    themeNoIndex =
        await SharedPreferenceService.getIntValue(
          StorageConstants.themeIndex,
        ) ??
        0;
  } catch (e) {
    log("⚠️ Failed to load theme pref: $e");
  }

  ThemeMode initialMode;
  switch (themeNoIndex) {
    case 0:
      initialMode = ThemeMode.light;
      break;
    case 1:
      initialMode = ThemeMode.light;
      break;
    default:
      initialMode = ThemeMode.light;
  }

  log("🚀 Calling runApp()");
  runApp(MyApp(initialMode));
}

class MyApp extends StatefulWidget {
  final ThemeMode initialMode;
  const MyApp(this.initialMode, {super.key});

  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  late ThemeMode themeMode;

  @override
  void initState() {
    super.initState();
    themeMode = widget.initialMode;
    WidgetsBinding.instance.addPostFrameCallback((_) {
    });
  }


  Future<void> setThemeMode(ThemeMode mode) async {
    if (themeMode == mode) return;
    setState(() => themeMode = mode);
    final val = mode == ThemeMode.system
        ? 2
        : mode == ThemeMode.light
        ? 1
        : 0;
    await SharedPreferenceService.saveIntValue(
      StorageConstants.themeIndex,
      val,
    );
  }

  @override
  Widget build(BuildContext context) {

    return ToastificationWrapper(
      config: ToastificationConfig(
        maxTitleLines: 2,
        maxDescriptionLines: 6,
        marginBuilder: (context, alignment) =>
            const EdgeInsets.fromLTRB(0, 16, 0, 110),
      ),
      child: GetMaterialApp(
        builder: (context, child) {
          final padding = MediaQuery.of(context).padding;
          return Overlay(
            initialEntries: [
              OverlayEntry(
                builder: (context) {
                  return NotificationListener<OverscrollIndicatorNotification>(
                    onNotification:
                        (OverscrollIndicatorNotification overscroll) {
                          overscroll.disallowIndicator();
                          return true;
                        },
                    child: Padding(
                      padding: EdgeInsets.only(bottom: padding.bottom),
                      child: NoInternet(widget: child!),
                    ),
                  );
                },
              ),
            ],
          );
        },
        debugShowCheckedModeBanner: false,
        themeMode: themeMode,
        theme: NehoAppTheme().lightTheme,
        darkTheme: NehoAppTheme().darkTheme,
        getPages: AppPages.routes,
        // initialRoute: RoutesConstants.splashScreen,
        initialRoute: AppPages.initial,
        locale: TranslationService.locale,
        translations: TranslationService(),
        scrollBehavior: MyBehavior(),
      ),
    );
  }
}

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}
