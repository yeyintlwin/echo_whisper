enum NotificationType {
  like,
  comment,
  follow,
  mention,
  share,
  friendRequest,
  system,
}

class AppNotification {
  final String id;
  final NotificationType type;
  final String title;
  final String? subtitle;
  final int? actorId;
  final String? actorUsername;
  final String? actorAvatarUrl;
  final String? targetId; // Post ID, Comment ID, etc.
  final String? targetType; // 'post', 'comment', 'user'
  final DateTime createdAt;
  final bool isRead;
  final Map<String, dynamic>? metadata;

  AppNotification({
    required this.id,
    required this.type,
    required this.title,
    this.subtitle,
    this.actorId,
    this.actorUsername,
    this.actorAvatarUrl,
    this.targetId,
    this.targetType,
    required this.createdAt,
    this.isRead = false,
    this.metadata,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'],
      type: NotificationType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => NotificationType.system,
      ),
      title: json['title'],
      subtitle: json['subtitle'],
      actorId: json['actorId'],
      actorUsername: json['actorUsername'],
      actorAvatarUrl: json['actorAvatarUrl'],
      targetId: json['targetId'],
      targetType: json['targetType'],
      createdAt: DateTime.parse(json['createdAt']),
      isRead: json['isRead'] ?? false,
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toString().split('.').last,
      'title': title,
      'subtitle': subtitle,
      'actorId': actorId,
      'actorUsername': actorUsername,
      'actorAvatarUrl': actorAvatarUrl,
      'targetId': targetId,
      'targetType': targetType,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
      'metadata': metadata,
    };
  }

  AppNotification copyWith({
    String? id,
    NotificationType? type,
    String? title,
    String? subtitle,
    int? actorId,
    String? actorUsername,
    String? actorAvatarUrl,
    String? targetId,
    String? targetType,
    DateTime? createdAt,
    bool? isRead,
    Map<String, dynamic>? metadata,
  }) {
    return AppNotification(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      actorId: actorId ?? this.actorId,
      actorUsername: actorUsername ?? this.actorUsername,
      actorAvatarUrl: actorAvatarUrl ?? this.actorAvatarUrl,
      targetId: targetId ?? this.targetId,
      targetType: targetType ?? this.targetType,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      metadata: metadata ?? this.metadata,
    );
  }
}
