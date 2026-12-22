import 'package:flutter/foundation.dart';
import 'queue_entry.dart';
import 'restaurant_table.dart';
import 'table_reservation.dart';

enum TableStatus { free, reserved }

@immutable
class TableOverview {
  final RestaurantTable table;
  final List<TableReservation> reservations;
  final List<QueueEntry> queue;

  const TableOverview({
    required this.table,
    required this.reservations,
    required this.queue,
  });

  TableReservation? get nextReservation =>
      reservations.isNotEmpty ? reservations.first : null;

  int get laterReservationsCount =>
      reservations.length > 1 ? reservations.length - 1 : 0;

  bool get isReserved => reservations.isNotEmpty;

  int get queueCount => queue.length;

  TableStatus get status =>
      isReserved ? TableStatus.reserved : TableStatus.free;

  TableOverview copyWith({
    RestaurantTable? table,
    List<TableReservation>? reservations,
    List<QueueEntry>? queue,
  }) {
    return TableOverview(
      table: table ?? this.table,
      reservations: reservations ?? this.reservations,
      queue: queue ?? this.queue,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TableOverview &&
          runtimeType == other.runtimeType &&
          table == other.table &&
          listEquals(reservations, other.reservations) &&
          listEquals(queue, other.queue);

  @override
  int get hashCode =>
      table.hashCode ^ Object.hashAll(reservations) ^ Object.hashAll(queue);
}
