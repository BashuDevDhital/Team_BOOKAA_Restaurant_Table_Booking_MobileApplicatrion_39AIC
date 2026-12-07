import 'package:flutter/material.dart';

/// Status of a queue entry.
enum QueueStatus {
  waiting,
  offered,
  accepted,
  expired,
  left,
}

extension QueueStatusExtension on QueueStatus {
  String get label {
    switch (this) {
      case QueueStatus.waiting:
        return 'Waiting';
      case QueueStatus.offered:
        return 'Table Offered';
      case QueueStatus.accepted:
        return 'Seated';
      case QueueStatus.expired:
        return 'Offer Expired';
      case QueueStatus.left:
        return 'Left Queue';
    }
  }

  Color get color {
    switch (this) {
      case QueueStatus.waiting:
        return const Color(0xFFB54708); // Amber
      case QueueStatus.offered:
        return const Color(0xFFFF6B0F); // Orange
      case QueueStatus.accepted:
        return const Color(0xFF2E9B5A); // Green
      case QueueStatus.expired:
        return const Color(0xFFD92D20); // Red
      case QueueStatus.left:
        return const Color(0xFF7A756C); // Gray
    }
  }

  Color get tint {
    switch (this) {
      case QueueStatus.waiting:
        return const Color(0xFFFEF0C7);
      case QueueStatus.offered:
        return const Color(0xFFFFE3D6);
      case QueueStatus.accepted:
        return const Color(0xFFE4EFE4);
      case QueueStatus.expired:
        return const Color(0xFFFEE4E2);
      case QueueStatus.left:
        return const Color(0xFFEDEDF0);
    }
  }
}

/// Source of entry into waiting queue.
enum QueueSource { app, walkIn }

extension QueueSourceExtension on QueueSource {
  String get label {
    switch (this) {
      case QueueSource.app:
        return 'Boo-KAA App';
      case QueueSource.walkIn:
        return 'Walk-in Host';
    }
  }
}

/// Single queue entry model.
class QueueEntry {
  final String id;
  final String customerName;
  final String phone;
  final int partySize;
  final String? preferredSection;
  final DateTime joinedAt;
  final QueueStatus status;
  final String? offeredTableName;
  final DateTime? offerExpiresAt;
  final QueueSource source;
  final String? removeReason;

  const QueueEntry({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.partySize,
    this.preferredSection,
    required this.joinedAt,
    this.status = QueueStatus.waiting,
    this.offeredTableName,
    this.offerExpiresAt,
    this.source = QueueSource.walkIn,
    this.removeReason,
  });

  int get waitingMinutes => DateTime.now().difference(joinedAt).inMinutes;

  QueueEntry copyWith({
    String? id,
    String? customerName,
    String? phone,
    int? partySize,
    String? preferredSection,
    DateTime? joinedAt,
    QueueStatus? status,
    String? offeredTableName,
    DateTime? offerExpiresAt,
    QueueSource? source,
    String? removeReason,
  }) {
    return QueueEntry(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      phone: phone ?? this.phone,
      partySize: partySize ?? this.partySize,
      preferredSection: preferredSection ?? this.preferredSection,
      joinedAt: joinedAt ?? this.joinedAt,
      status: status ?? this.status,
      offeredTableName: offeredTableName ?? this.offeredTableName,
      offerExpiresAt: offerExpiresAt ?? this.offerExpiresAt,
      source: source ?? this.source,
      removeReason: removeReason ?? this.removeReason,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'customerName': customerName,
        'phone': phone,
        'partySize': partySize,
        'preferredSection': preferredSection,
        'joinedAt': joinedAt.toIso8601String(),
        'status': status.index,
        'offeredTableName': offeredTableName,
        'offerExpiresAt': offerExpiresAt?.toIso8601String(),
        'source': source.index,
        'removeReason': removeReason,
      };

  factory QueueEntry.fromJson(Map<String, dynamic> json) => QueueEntry(
        id: json['id'] as String,
        customerName: json['customerName'] as String,
        phone: json['phone'] as String,
        partySize: json['partySize'] as int,
        preferredSection: json['preferredSection'] as String?,
        joinedAt: DateTime.parse(json['joinedAt'] as String),
        status: QueueStatus.values[json['status'] as int],
        offeredTableName: json['offeredTableName'] as String?,
        offerExpiresAt: json['offerExpiresAt'] != null
            ? DateTime.parse(json['offerExpiresAt'] as String)
            : null,
        source: QueueSource.values[json['source'] as int],
        removeReason: json['removeReason'] as String?,
      );
}

/// Global settings for queue management.
class QueueSettings {
  final int offerTimeLimitMinutes;
  final bool isPaused;

  const QueueSettings({
    this.offerTimeLimitMinutes = 5,
    this.isPaused = false,
  });

  QueueSettings copyWith({
    int? offerTimeLimitMinutes,
    bool? isPaused,
  }) {
    return QueueSettings(
      offerTimeLimitMinutes:
          offerTimeLimitMinutes ?? this.offerTimeLimitMinutes,
      isPaused: isPaused ?? this.isPaused,
    );
  }
}
