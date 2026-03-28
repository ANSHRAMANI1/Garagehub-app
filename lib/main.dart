import 'dart:developer';
import 'dart:io';
import 'dart:async';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/commons/behaviour/behaviour.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_pages.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/storage_constants.dart';
import 'package:garage_hub/infrastructure/lang/translation_service.dart';
// ✅ Import new services
import 'package:garage_hub/infrastructure/services/fcm_service.dart';
import 'package:garage_hub/infrastructure/services/notification_service.dart';
import 'package:garage_hub/infrastructure/shared/network/no_internet_view.dart';
import 'package:garage_hub/infrastructure/shared/shared_preference_service.dart';
import 'package:garage_hub/infrastructure/services/auth_service.dart';
import 'package:garage_hub/infrastructure/services/app_notification_service.dart';
import 'package:garage_hub/infrastructure/services/customer_service.dart';
import 'package:garage_hub/infrastructure/services/billing_service.dart';
import 'package:garage_hub/infrastructure/services/dropdown_config_service.dart';
import 'package:garage_hub/infrastructure/services/inventory_service.dart';
import 'package:garage_hub/infrastructure/services/profile_service.dart';
import 'package:garage_hub/infrastructure/services/android_home_widget_service.dart';
import 'package:garage_hub/infrastructure/services/notification_navigation_service.dart';
import 'package:home_widget/home_widget.dart';
import 'package:toastification/toastification.dart';

import 'package:flutter/services.dart';

import 'firebase_options.dart';

void main() async {
  debugPrint("🚀🚀🚀 MAIN FUNCTION STARTED 🚀🚀🚀");
  isMainAppRunning = true;
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await dotenv.load(fileName: '.env');

  try {
    // Initialize Firebase
    if(kIsWeb){
      await Firebase.initializeApp(options: DefaultFirebaseOptions.web);

    }else{
      await Firebase.initializeApp();

    }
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
      NotificationChannel(
        channelKey: 'job_updates',
        channelName: 'Job Updates',
        channelDescription: 'Job card and workflow notifications',
        importance: NotificationImportance.High,
        defaultColor: ColorConstants.primaryBtnColor,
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
  try {
    await SharedPreferenceService.getIntValue(StorageConstants.themeIndex);
  } catch (e) {
    log("⚠️ Failed to load theme pref: $e");
  }

  if(!kIsWeb){
    await AndroidHomeWidgetService.initialize();
    await AndroidHomeWidgetService.syncMechanicWidget();
  }
  log("🚀 Calling runApp()");
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  StreamSubscription<Uri?>? _widgetLaunchSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _handleInitialHomeWidgetLaunch();
      _widgetLaunchSubscription = HomeWidget.widgetClicked.listen((Uri? uri) {
        _handleHomeWidgetLaunch(uri);
      });
    });
  }

  @override
  void dispose() {
    _widgetLaunchSubscription?.cancel();
    super.dispose();
  }

  Future<void> _handleInitialHomeWidgetLaunch() async {
    final Uri? uri = await HomeWidget.initiallyLaunchedFromHomeWidget();
    await _handleHomeWidgetLaunch(uri);
  }

  Future<void> _handleHomeWidgetLaunch(Uri? uri) async {
    if (uri == null || uri.host.trim().toLowerCase() != 'open') {
      return;
    }

    final String jobId = uri.queryParameters['jobId']?.trim() ?? '';
    if (jobId.isEmpty) {
      return;
    }

    await NotificationNavigationService.instance.openNotification(
      referenceId: jobId,
      referenceType: 'job_card',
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
        themeMode: ThemeMode.light,
        navigatorKey: Keys.navKey,
        initialBinding: BindingsBuilder(() {
          Get.put(AuthService());
          Get.put(AppNotificationService());
          Get.put(BillingService());
          Get.put(CustomerService());
          Get.put(DropdownConfigService());
          Get.put(InventoryService());
          Get.put(ProfileService());
        }),
        theme: ThemeData(
          brightness: Brightness.light,
          useMaterial3: true,
          scaffoldBackgroundColor: ColorConstants.backgroundColor,
          canvasColor: ColorConstants.white,
          cardColor: ColorConstants.white,
          colorScheme:  ColorScheme.light(
            primary: ColorConstants.primaryBtnColor,
            onPrimary: ColorConstants.primaryBtnTextColor,
            surface: ColorConstants.white,
            onSurface: ColorConstants.black,
          ),
          primaryColor: ColorConstants.primaryBtnColor,
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorConstants.primaryBtnColor,
              foregroundColor: ColorConstants.primaryBtnTextColor,
            ),
          ),
          popupMenuTheme: PopupMenuThemeData(
            color: ColorConstants.white,
            surfaceTintColor: Colors.transparent,
            textStyle:  TextStyle(color: ColorConstants.black),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: ColorConstants.primaryBtnLightColor),
            ),
          ),
          dialogTheme: DialogThemeData(
            backgroundColor: ColorConstants.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          menuTheme: MenuThemeData(
            style: MenuStyle(
              backgroundColor: WidgetStateProperty.all(ColorConstants.white),
              surfaceTintColor: WidgetStateProperty.all(Colors.transparent),
              side: WidgetStateProperty.all(
                const BorderSide(color: ColorConstants.primaryBtnLightColor),
              ),
              shape: WidgetStateProperty.all(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          datePickerTheme: DatePickerThemeData(
            backgroundColor: ColorConstants.white,
            surfaceTintColor: Colors.transparent,
            headerBackgroundColor: ColorConstants.primaryBtnColor,
            headerForegroundColor: ColorConstants.white,
            dayForegroundColor: WidgetStateProperty.resolveWith<Color?>(
              (Set<WidgetState> states) {
                if (states.contains(WidgetState.selected)) {
                  return ColorConstants.white;
                }
                return ColorConstants.black;
              },
            ),
            dayBackgroundColor: WidgetStateProperty.resolveWith<Color?>(
              (Set<WidgetState> states) {
                if (states.contains(WidgetState.selected)) {
                  return ColorConstants.primaryBtnColor;
                }
                return null;
              },
            ),
            todayForegroundColor: WidgetStateProperty.all(
              ColorConstants.primaryBtnColor,
            ),
            todayBorder: const BorderSide(
              color: ColorConstants.primaryBtnColor,
            ),
            cancelButtonStyle: TextButton.styleFrom(
              foregroundColor: ColorConstants.primaryBtnColor,
            ),
            confirmButtonStyle: TextButton.styleFrom(
              foregroundColor: ColorConstants.primaryBtnColor,
            ),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: ColorConstants.backgroundColor,
            surfaceTintColor: Colors.transparent,
          ),
        ),
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          useMaterial3: true,
          scaffoldBackgroundColor: ColorConstants.backgroundColor,
          canvasColor: ColorConstants.white,
          cardColor: ColorConstants.white,
          colorScheme:  ColorScheme.dark(
            primary: ColorConstants.primaryBtnColor,
            onPrimary: ColorConstants.primaryBtnTextColor,
            surface: ColorConstants.white,
            onSurface: ColorConstants.black,
          ),
          primaryColor: ColorConstants.primaryBtnColor,
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorConstants.primaryBtnColor,
              foregroundColor: ColorConstants.primaryBtnTextColor,
            ),
          ),
          popupMenuTheme: PopupMenuThemeData(
            color: ColorConstants.white,
            surfaceTintColor: Colors.transparent,
            textStyle:  TextStyle(color: ColorConstants.black),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: ColorConstants.primaryBtnLightColor),
            ),
          ),
          dialogTheme: DialogThemeData(
            backgroundColor: ColorConstants.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          menuTheme: MenuThemeData(
            style: MenuStyle(
              backgroundColor: WidgetStateProperty.all(ColorConstants.white),
              surfaceTintColor: WidgetStateProperty.all(Colors.transparent),
              side: WidgetStateProperty.all(
                const BorderSide(color: ColorConstants.primaryBtnLightColor),
              ),
              shape: WidgetStateProperty.all(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          datePickerTheme: DatePickerThemeData(
            backgroundColor: ColorConstants.white,
            surfaceTintColor: Colors.transparent,
            headerBackgroundColor: ColorConstants.primaryBtnColor,
            headerForegroundColor: ColorConstants.white,
            dayForegroundColor: WidgetStateProperty.resolveWith<Color?>(
              (Set<WidgetState> states) {
                if (states.contains(WidgetState.selected)) {
                  return ColorConstants.white;
                }
                return ColorConstants.black;
              },
            ),
            dayBackgroundColor: WidgetStateProperty.resolveWith<Color?>(
              (Set<WidgetState> states) {
                if (states.contains(WidgetState.selected)) {
                  return ColorConstants.primaryBtnColor;
                }
                return null;
              },
            ),
            todayForegroundColor: WidgetStateProperty.all(
              ColorConstants.primaryBtnColor,
            ),
            todayBorder: const BorderSide(
              color: ColorConstants.primaryBtnColor,
            ),
            cancelButtonStyle: TextButton.styleFrom(
              foregroundColor: ColorConstants.primaryBtnColor,
            ),
            confirmButtonStyle: TextButton.styleFrom(
              foregroundColor: ColorConstants.primaryBtnColor,
            ),
          ),
          appBarTheme:  AppBarTheme(
            backgroundColor: ColorConstants.backgroundColor,
            surfaceTintColor: Colors.transparent,
          ),
        ),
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
