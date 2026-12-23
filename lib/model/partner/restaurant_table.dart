import 'package:flutter/foundation.dart';

@immutable
class RestaurantTable {
  final String id;
  final int number;
  final int seats;

  const RestaurantTable({
    required this.id,
    required this.number,
    required this.seats,
  });

  RestaurantTable copyWith({
    String? id,
    int? number,
    int? seats,
  }) {
    return RestaurantTable(
      id: id ?? this.id,
      number: number ?? this.number,
      seats: seats ?? this.seats,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RestaurantTable &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          number == other.number &&
          seats == other.seats;

  @override
  int get hashCode => id.hashCode ^ number.hashCode ^ seats.hashCode;
}
