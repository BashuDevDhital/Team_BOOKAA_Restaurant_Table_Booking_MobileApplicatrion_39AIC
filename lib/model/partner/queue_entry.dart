import 'package:flutter/foundation.dart';

@immutable
class QueueEntry {
  final String id;
  final String tableId;
  final String customerName;
  final int partySize;
  final DateTime joinedAt;

  const QueueEntry({
    required this.id,
    required this.tableId,
    required this.customerName,
    required this.partySize,
    required this.joinedAt,
  });

  QueueEntry copyWith({
    String? id,
    String? tableId,
    String? customerName,
    int? partySize,
    DateTime? joinedAt,
  }) {
    return QueueEntry(
      id: id ?? this.id,
      tableId: tableId ?? this.tableId,
      customerName: customerName ?? this.customerName,
      partySize: partySize ?? this.partySize,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QueueEntry &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          tableId == other.tableId &&
          customerName == other.customerName &&
          partySize == other.partySize &&
          joinedAt == other.joinedAt;

  @override
  int get hashCode =>
      id.hashCode ^
      tableId.hashCode ^
      customerName.hashCode ^
      partySize.hashCode ^
      joinedAt.hashCode;
}
