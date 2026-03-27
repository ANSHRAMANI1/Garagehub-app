import 'package:cloud_firestore/cloud_firestore.dart';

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
    return <String, dynamic>{
      'text': text,
      'isBold': isBold,
    };
  }
}

class NotificationItem {
  final String id;
  final String title;
  final String body;
  final List<TextSegment> message;
  final String time;
  final bool isRead;
  final DateTime createdAt;
  final String referenceId;
  final String referenceType;

  NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.message,
    required this.time,
    required this.isRead,
    required this.createdAt,
    required this.referenceId,
    required this.referenceType,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    final List<TextSegment> messageList = (json['message'] as List?)
            ?.map((item) => TextSegment.fromJson(item as Map<String, dynamic>))
            .toList() ??
        <TextSegment>[];

    return NotificationItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      message: messageList,
      time: json['time'] ?? '',
      isRead: json['isRead'] == true,
      createdAt: _parseDate(json['createdAt']),
      referenceId: (json['referenceId'] ?? '').toString(),
      referenceType: (json['referenceType'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'body': body,
      'message': message.map((seg) => seg.toJson()).toList(),
      'time': time,
      'isRead': isRead,
      'createdAt': createdAt.toIso8601String(),
      'referenceId': referenceId,
      'referenceType': referenceType,
    };
  }

  factory NotificationItem.fromFirestore(
    Map<String, dynamic> json, {
    required String id,
    required String time,
  }) {
    final String title = (json['title'] ?? '').toString().trim();
    final String body = (json['body'] ?? '').toString().trim();
    final List<TextSegment> segments = <TextSegment>[
      if (title.isNotEmpty) TextSegment(text: '$title ', isBold: true),
      if (body.isNotEmpty) TextSegment(text: body, isBold: false),
    ];

    return NotificationItem(
      id: id,
      title: title,
      body: body,
      message: segments,
      time: time,
      isRead: json['isRead'] == true,
      createdAt: _parseDate(json['createdAt']),
      referenceId: (json['referenceId'] ?? '').toString(),
      referenceType: (json['referenceType'] ?? '').toString(),
    );
  }
}

class NotificationGroup {
  final String dateLabel;
  final List<NotificationItem> items;

  NotificationGroup({
    required this.dateLabel,
    required this.items,
  });

  factory NotificationGroup.fromJson(Map<String, dynamic> json) {
    final List<NotificationItem> itemsList = (json['items'] as List?)
            ?.map(
              (item) => NotificationItem.fromJson(item as Map<String, dynamic>),
            )
            .toList() ??
        <NotificationItem>[];

    return NotificationGroup(
      dateLabel: json['dateLabel'] ?? '',
      items: itemsList,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'dateLabel': dateLabel,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}

DateTime _parseDate(dynamic value) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  if (value is String && value.trim().isNotEmpty) {
    return DateTime.tryParse(value.trim()) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }
  return DateTime.fromMillisecondsSinceEpoch(0);
}
