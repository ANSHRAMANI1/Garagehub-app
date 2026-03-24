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
  final List<TextSegment> message;
  final String time;

  NotificationItem({
    required this.message,
    required this.time,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    final List<TextSegment> messageList = (json['message'] as List?)
            ?.map((item) => TextSegment.fromJson(item as Map<String, dynamic>))
            .toList() ??
        <TextSegment>[];

    return NotificationItem(
      message: messageList,
      time: json['time'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'message': message.map((seg) => seg.toJson()).toList(),
      'time': time,
    };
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
