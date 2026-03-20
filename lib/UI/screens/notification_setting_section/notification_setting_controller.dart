import 'package:get/get.dart';

class NotificationSettingController extends GetxController {
  String screenTitle = 'Notification settings';

  String notificationSectionTitle = 'Notification';
  String emailSectionTitle = 'Email Notification';
  String soundSectionTitle = 'Sounds';

  bool isDesktopNotificationEnabled = true;
  bool isUnreadBadgeEnabled = false;
  bool isCommunicationEmailEnabled = true;
  bool isSoundDisabled = false;

  List<String> timeOutOptions = <String>[
    '5 minutes',
    '10 minutes',
    '15 minutes',
    '30 minutes',
  ];
  String selectedTimeOut = '10 minutes';

  void onBack() {
    Get.back();
  }

  void toggleDesktopNotification(bool value) {
    isDesktopNotificationEnabled = value;
    update();
  }

  void toggleUnreadBadge(bool value) {
    isUnreadBadgeEnabled = value;
    update();
  }

  void toggleCommunicationEmail(bool value) {
    isCommunicationEmailEnabled = value;
    update();
  }

  void toggleMuteSounds(bool value) {
    isSoundDisabled = value;
    update();
  }

  void selectTimeOut(String? value) {
    if (value == null || value.isEmpty) return;
    selectedTimeOut = value;
    update();
  }
}
