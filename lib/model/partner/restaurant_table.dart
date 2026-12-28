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

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'number': number,
      'seats': seats,
    };
  }

  factory RestaurantTable.fromMap(Map<String, dynamic> map) {
    return RestaurantTable(
      id: map['id'] as String? ?? '',
      number: (map['number'] as num?)?.toInt() ?? 0,
      seats: (map['seats'] as num?)?.toInt() ?? 0,
    );
  }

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
