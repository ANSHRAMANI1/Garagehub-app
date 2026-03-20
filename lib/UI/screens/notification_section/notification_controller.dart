import 'package:get/get.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// MODELS
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

/// A segment of text — either plain or bold
class TextSegment {
  final String text;
  final bool isBold;
  
  TextSegment({required this.text, this.isBold = false});
  
  factory TextSegment.fromJson(Map<String, dynamic> json) {
    return TextSegment(
      text: json['text'] ?? '',
      isBold: json['isBold'] ?? false,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'isBold': isBold,
    };
  }
}

/// A single notification item
class NotificationItem {
  final List<TextSegment> message;
  final String time;
  
  NotificationItem({
    required this.message,
    required this.time,
  });
  
  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    final messageList = (json['message'] as List?)
        ?.map((item) => TextSegment.fromJson(item as Map<String, dynamic>))
        .toList() ?? [];
        
    return NotificationItem(
      message: messageList,
      time: json['time'] ?? '',
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'message': message.map((seg) => seg.toJson()).toList(),
      'time': time,
    };
  }
}

/// A group of notifications under a date label
class NotificationGroup {
  final String dateLabel;
  final List<NotificationItem> items;
  
  NotificationGroup({
    required this.dateLabel,
    required this.items,
  });
  
  factory NotificationGroup.fromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List?)
        ?.map((item) => NotificationItem.fromJson(item as Map<String, dynamic>))
        .toList() ?? [];
        
    return NotificationGroup(
      dateLabel: json['dateLabel'] ?? '',
      items: itemsList,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'dateLabel': dateLabel,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// NOTIFICATION CONTROLLER
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class NotificationController extends GetxController {
  List<NotificationGroup> groupedNotifications = [];

  @override
  void onInit() {
    super.onInit();
    _loadNotifications();
  }

  void _loadNotifications() {
    // TODO: Replace with API data
    final notificationsData = [
      {
        'date': '2025-03-11T11:00:00.000Z',
        'time': '2h ago',
        'message': [
          {'text': 'Job Card ', 'isBold': false},
          {'text': '#JC1023', 'isBold': true},
          {'text': ' has been created for vehicle ', 'isBold': false},
          {'text': 'GJ05AB1234.', 'isBold': true},
        ],
      },
      {
        'date': '2025-03-11T09:00:00.000Z',
        'time': '4h ago',
        'message': [
          {'text': 'Vehicle ', 'isBold': false},
          {'text': 'GJ01CD9876', 'isBold': true},
          {'text': ' has arrived for service.', 'isBold': false},
        ],
      },
      {
        'date': '2025-03-11T07:00:00.000Z',
        'time': '6h ago',
        'message': [
          {'text': 'Engine Oil (5W30) is ', 'isBold': false},
          {'text': 'low on stock.', 'isBold': true},
        ],
      },
      {
        'date': '2025-03-10T11:00:00.000Z',
        'time': '2h ago',
        'message': [
          {'text': 'New stock added', 'isBold': true},
          {'text': ': Air Filter (Qty: 50).', 'isBold': false},
        ],
      },
      {
        'date': '2025-03-10T09:00:00.000Z',
        'time': '2h ago',
        'message': [
          {'text': 'You have been ', 'isBold': false},
          {'text': 'assigned a new task', 'isBold': true},
          {'text': ': AC Service.', 'isBold': false},
        ],
      },
      {
        'date': '2025-03-10T07:00:00.000Z',
        'time': '2h ago',
        'message': [
          {'text': 'Balance payment pending for ', 'isBold': false},
          {'text': 'Job Card\n#JC1028.', 'isBold': true},
        ],
      },
      {
        'date': '2025-03-10T05:00:00.000Z',
        'time': '2h ago',
        'message': [
          {'text': 'Invoice ', 'isBold': false},
          {'text': '#INV2305', 'isBold': true},
          {'text': ' generated for Job Card ', 'isBold': false},
          {'text': '#JC1023.', 'isBold': true},
        ],
      },
      {
        'date': '2025-03-10T03:00:00.000Z',
        'time': '2h ago',
        'message': [
          {'text': 'Delay reported for painting work on ', 'isBold': false},
          {'text': 'Job Card #JC1024.', 'isBold': true},
        ],
      },
      {
        'date': '2025-03-10T03:00:00.000Z',
        'time': '2h ago',
        'message': [
          {'text': 'Job Card ', 'isBold': false},
          {'text': '#JC1023', 'isBold': true},
          {'text': ' has been created for vehicle ', 'isBold': false},
          {'text': 'GJ05AB1234.', 'isBold': true},
        ],
      },
    ];

    // Group notifications by date and calculate labels
    groupedNotifications = _groupNotificationsByDate(notificationsData);
    update();
  }

  /// Group notifications by date from Firebase
  List<NotificationGroup> _groupNotificationsByDate(List<Map<String, dynamic>> notificationsData) {
    final Map<String, List<Map<String, dynamic>>> groupedData = {};
    
    for (final notification in notificationsData) {
      final notificationDate = notification['date'] as String;
      String dateLabel = _formatDateLabel(notificationDate);
      
      if (!groupedData.containsKey(dateLabel)) {
        groupedData[dateLabel] = [];
      }
      groupedData[dateLabel]!.add(notification);
    }
    
    return groupedData.entries.map((entry) {
      return NotificationGroup(
        dateLabel: entry.key,
        items: entry.value.map((item) => NotificationItem.fromJson(item)).toList(),
      );
    }).toList();
  }

  /// Format date label from Firebase date string
  String _formatDateLabel(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final difference = now.difference(date);
      
      if (difference.inDays == 0) {
        return 'Just now';
      } else if (difference.inDays < 24) {
        final hours = difference.inHours;
        return '${hours.round()}h ago';
      } else if (difference.inDays < 7) {
        return '${difference.inDays}d ago';
      } else if (difference.inDays < 30) {
        final weeks = difference.inDays ~/ 7;
        return '${weeks}w ago';
      } else if (difference.inDays < 365) {
        final months = (difference.inDays ~/ 30);
        return '${months}mo ago';
      } else {
        final years = (difference.inDays ~/ 365);
        return '${years}y ago';
      }
    } catch (e) {
      return dateStr; // Fallback to original string if parsing fails
    }
  }
}