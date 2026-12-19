import 'package:flutter/foundation.dart';

@immutable
class MenuItem {
  final String id;
  final String name;
  final int price;

  const MenuItem({
    required this.id,
    required this.name,
    required this.price,
  });

  MenuItem copyWith({
    String? id,
    String? name,
    int? price,
  }) {
    return MenuItem(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MenuItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          price == other.price;

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ price.hashCode;
}
