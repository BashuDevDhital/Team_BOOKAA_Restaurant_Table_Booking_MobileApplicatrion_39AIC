import 'package:flutter/foundation.dart';

@immutable
class PreOrderItem {
  final String name;
  final int quantity;
  final double unitPrice;

  const PreOrderItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  double get lineTotal => quantity * unitPrice;

  PreOrderItem copyWith({
    String? name,
    int? quantity,
    double? unitPrice,
  }) {
    return PreOrderItem(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PreOrderItem &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          quantity == other.quantity &&
          unitPrice == other.unitPrice;

  @override
  int get hashCode => name.hashCode ^ quantity.hashCode ^ unitPrice.hashCode;
}

@immutable
class PreOrder {
  final String id;
  final String reservationId;
  final String tableId;
  final int tableNumber;
  final String customerName;
  final int guests;
  final DateTime reservationTime;
  final List<PreOrderItem> items;

  const PreOrder({
    required this.id,
    required this.reservationId,
    required this.tableId,
    required this.tableNumber,
    required this.customerName,
    required this.guests,
    required this.reservationTime,
    required this.items,
  });

  double get total => items.fold(0.0, (sum, item) => sum + item.lineTotal);

  PreOrder copyWith({
    String? id,
    String? reservationId,
    String? tableId,
    int? tableNumber,
    String? customerName,
    int? guests,
    DateTime? reservationTime,
    List<PreOrderItem>? items,
  }) {
    return PreOrder(
      id: id ?? this.id,
      reservationId: reservationId ?? this.reservationId,
      tableId: tableId ?? this.tableId,
      tableNumber: tableNumber ?? this.tableNumber,
      customerName: customerName ?? this.customerName,
      guests: guests ?? this.guests,
      reservationTime: reservationTime ?? this.reservationTime,
      items: items ?? this.items,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PreOrder &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          reservationId == other.reservationId &&
          tableId == other.tableId &&
          tableNumber == other.tableNumber &&
          customerName == other.customerName &&
          guests == other.guests &&
          reservationTime == other.reservationTime &&
          listEquals(items, other.items);

  @override
  int get hashCode =>
      id.hashCode ^
      reservationId.hashCode ^
      tableId.hashCode ^
      tableNumber.hashCode ^
      customerName.hashCode ^
      guests.hashCode ^
      reservationTime.hashCode ^
      Object.hashAll(items);
}
