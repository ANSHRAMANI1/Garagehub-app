import 'dart:async';

import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/models/notification_models.dart';
import 'package:garage_hub/infrastructure/services/app_notification_service.dart';
import 'package:garage_hub/infrastructure/services/notification_navigation_service.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// NOTIFICATION CONTROLLER
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class NotificationController extends GetxController {
  List<NotificationGroup> groupedNotifications = [];
  StreamSubscription<List<AppNotificationRecord>>? _subscription;

  @override
  void onInit() {
    super.onInit();
    _subscribeNotifications();
  }

  void _subscribeNotifications() {
    _subscription?.cancel();
    _subscription = AppNotificationService.to.watchCurrentUserNotifications().listen(
      (List<AppNotificationRecord> records) {
        final List<NotificationItem> items = records
            .map(
              (AppNotificationRecord record) => NotificationItem(
                id: record.id,
                title: record.title,
                body: record.body,
                message: <TextSegment>[
                  if (record.title.trim().isNotEmpty)
                    TextSegment(text: '${record.title} ', isBold: true),
                  if (record.body.trim().isNotEmpty)
                    TextSegment(text: record.body, isBold: false),
                ],
                time: _formatTimeAgo(record.createdAt),
                isRead: record.isRead,
                createdAt: record.createdAt,
                referenceId: record.referenceId,
                referenceType: record.referenceType,
              ),
            )
            .toList();
        groupedNotifications = _groupNotificationsByDate(items);
        update();
      },
    );
  }

  List<NotificationGroup> _groupNotificationsByDate(List<NotificationItem> items) {
    final Map<String, List<NotificationItem>> groupedData =
        <String, List<NotificationItem>>{};

    for (final NotificationItem item in items) {
      final String dateLabel = _formatDateLabel(item.createdAt);
      groupedData.putIfAbsent(dateLabel, () => <NotificationItem>[]).add(item);
    }

    return groupedData.entries.map((entry) {
      return NotificationGroup(
        dateLabel: entry.key,
        items: entry.value,
      );
    }).toList();
  }

  String _formatDateLabel(DateTime date) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime target = DateTime(date.year, date.month, date.day);
    final int dayDiff = today.difference(target).inDays;

    if (dayDiff <= 0) {
      return 'Today';
    }
    if (dayDiff == 1) {
      return 'Yesterday';
    }
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _formatTimeAgo(DateTime date) {
    final Duration difference = DateTime.now().difference(date);
    if (difference.inMinutes < 1) {
      return 'Now';
    }
    if (difference.inHours < 1) {
      return '${difference.inMinutes}m';
    }
    if (difference.inDays < 1) {
      return '${difference.inHours}h';
    }
    return '${difference.inDays}d';
  }

  Future<void> onNotificationTap(NotificationItem item) async {
    await NotificationNavigationService.instance.openNotification(
      referenceId: item.referenceId,
      referenceType: item.referenceType,
      notificationId: item.id,
    );
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
