import 'package:flutter/material.dart';

/// Notification type enum.
enum NotificationType {
  newBooking,
  bookingCancelled,
  paymentConfirmed,
  newPreOrder,
  queueUpdate,
  refundUpdate,
  system,
}

extension NotificationTypeExtension on NotificationType {
  String get label {
    switch (this) {
      case NotificationType.newBooking:
        return 'New Booking';
      case NotificationType.bookingCancelled:
        return 'Booking Cancelled';
      case NotificationType.paymentConfirmed:
        return 'Payment Confirmed';
      case NotificationType.newPreOrder:
        return 'New Pre-Order';
      case NotificationType.queueUpdate:
        return 'Queue Update';
      case NotificationType.refundUpdate:
        return 'Refund Status';
      case NotificationType.system:
        return 'System Alert';
    }
  }

  IconData get icon {
    switch (this) {
      case NotificationType.newBooking:
        return Icons.event_available_rounded;
      case NotificationType.bookingCancelled:
        return Icons.event_busy_rounded;
      case NotificationType.paymentConfirmed:
        return Icons.payments_rounded;
      case NotificationType.newPreOrder:
        return Icons.restaurant_menu_rounded;
      case NotificationType.queueUpdate:
        return Icons.people_outline_rounded;
      case NotificationType.refundUpdate:
        return Icons.account_balance_wallet_rounded;
      case NotificationType.system:
        return Icons.info_outline_rounded;
    }
  }

  Color get color {
    switch (this) {
      case NotificationType.newBooking:
        return const Color(0xFFFF6B0F);
      case NotificationType.bookingCancelled:
        return const Color(0xFFD92D20);
      case NotificationType.paymentConfirmed:
        return const Color(0xFF2E9B5A);
      case NotificationType.newPreOrder:
        return const Color(0xFFB54708);
      case NotificationType.queueUpdate:
        return const Color(0xFF2F6FDB);
      case NotificationType.refundUpdate:
        return const Color(0xFF0F8B8D);
      case NotificationType.system:
        return const Color(0xFF7A756C);
    }
  }

  Color get tint {
    switch (this) {
      case NotificationType.newBooking:
        return const Color(0xFFFFE3D6);
      case NotificationType.bookingCancelled:
        return const Color(0xFFFEE4E2);
      case NotificationType.paymentConfirmed:
        return const Color(0xFFE4EFE4);
      case NotificationType.newPreOrder:
        return const Color(0xFFFEF0C7);
      case NotificationType.queueUpdate:
        return const Color(0xFFE3EDFF);
      case NotificationType.refundUpdate:
        return const Color(0xFFE0F2F1);
      case NotificationType.system:
        return const Color(0xFFEDEDF0);
    }
  }
}

/// Primary AppNotification domain model.
class AppNotification {
  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;
  final String? targetType; // 'booking', 'order', 'queue'
  final String? targetId; // 'BK-1042', 'OD-2041'

  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
    this.targetType,
    this.targetId,
  });

  AppNotification copyWith({
    String? id,
    NotificationType? type,
    String? title,
    String? body,
    DateTime? createdAt,
    bool? isRead,
    String? targetType,
    String? targetId,
  }) {
    return AppNotification(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.index,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
        'targetType': targetType,
        'targetId': targetId,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] as String,
        type: NotificationType.values[json['type'] as int],
        title: json['title'] as String,
        body: json['body'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        isRead: json['isRead'] as bool? ?? false,
        targetType: json['targetType'] as String?,
        targetId: json['targetId'] as String?,
      );
}
