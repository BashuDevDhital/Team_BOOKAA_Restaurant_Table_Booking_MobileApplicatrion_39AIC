import 'package:flutter/foundation.dart';

@immutable
class TableReservation {
  final String id;
  final String tableId;
  final String customerName;
  final int guests;
  final DateTime time;
  final bool hasPreOrder;

  const TableReservation({
    required this.id,
    required this.tableId,
    required this.customerName,
    required this.guests,
    required this.time,
    required this.hasPreOrder,
  });

  TableReservation copyWith({
    String? id,
    String? tableId,
    String? customerName,
    int? guests,
    DateTime? time,
    bool? hasPreOrder,
  }) {
    return TableReservation(
      id: id ?? this.id,
      tableId: tableId ?? this.tableId,
      customerName: customerName ?? this.customerName,
      guests: guests ?? this.guests,
      time: time ?? this.time,
      hasPreOrder: hasPreOrder ?? this.hasPreOrder,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TableReservation &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          tableId == other.tableId &&
          customerName == other.customerName &&
          guests == other.guests &&
          time == other.time &&
          hasPreOrder == other.hasPreOrder;

  @override
  int get hashCode =>
      id.hashCode ^
      tableId.hashCode ^
      customerName.hashCode ^
      guests.hashCode ^
      time.hashCode ^
      hasPreOrder.hashCode;
}
