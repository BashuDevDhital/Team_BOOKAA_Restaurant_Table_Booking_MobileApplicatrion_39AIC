import 'package:flutter/foundation.dart';

@immutable
class MenuItem {
  final String id;
  final String name;
  final String description;
  final int price;
  final String? photoPath;
  final bool isChefSpecial;

  const MenuItem({
    required this.id,
    required this.name,
    this.description = '',
    required this.price,
    this.photoPath,
    this.isChefSpecial = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'photoPath': photoPath,
      'isChefSpecial': isChefSpecial,
    };
  }

  factory MenuItem.fromMap(Map<String, dynamic> map) {
    return MenuItem(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      price: (map['price'] as num?)?.toInt() ?? 0,
      photoPath: map['photoPath'] as String?,
      isChefSpecial: map['isChefSpecial'] as bool? ?? false,
    );
  }

  MenuItem copyWith({
    String? id,
    String? name,
    String? description,
    int? price,
    String? photoPath,
    bool? isChefSpecial,
  }) {
    return MenuItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      photoPath: photoPath ?? this.photoPath,
      isChefSpecial: isChefSpecial ?? this.isChefSpecial,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MenuItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          description == other.description &&
          price == other.price &&
          photoPath == other.photoPath &&
          isChefSpecial == other.isChefSpecial;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      description.hashCode ^
      price.hashCode ^
      photoPath.hashCode ^
      isChefSpecial.hashCode;
}
