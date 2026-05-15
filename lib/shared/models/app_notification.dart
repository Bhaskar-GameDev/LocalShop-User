enum AppNotificationType {
  offer,
  restock,
  order,
  discovery,
}

AppNotificationType notificationTypeFromString(String value) {
  switch (value) {
    case 'restock':
      return AppNotificationType.restock;
    case 'order':
      return AppNotificationType.order;
    case 'discovery':
      return AppNotificationType.discovery;
    default:
      return AppNotificationType.offer;
  }
}

class AppNotificationModel {
  const AppNotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.type,
    required this.isRead,
    required this.visualKey,
  });

  final String id;
  final String title;
  final String body;
  final String timeLabel;
  final AppNotificationType type;
  final bool isRead;
  final String visualKey;

  AppNotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    String? timeLabel,
    AppNotificationType? type,
    bool? isRead,
    String? visualKey,
  }) {
    return AppNotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      timeLabel: timeLabel ?? this.timeLabel,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      visualKey: visualKey ?? this.visualKey,
    );
  }

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    return AppNotificationModel(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      timeLabel: json['timeLabel'] as String,
      type: notificationTypeFromString(json['type'] as String),
      isRead: json['isRead'] as bool,
      visualKey: json['visualKey'] as String,
    );
  }
}
