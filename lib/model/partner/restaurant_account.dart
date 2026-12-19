import 'package:flutter/material.dart';

enum ContactType { email, phone }

@immutable
class RestaurantAccount {
  final String id;
  final String name;
  final String address;
  final String contact;
  final ContactType contactType;
  final TimeOfDay opensAt;
  final TimeOfDay closesAt;
  final String? photoPath;

  const RestaurantAccount({
    required this.id,
    required this.name,
    required this.address,
    required this.contact,
    required this.contactType,
    required this.opensAt,
    required this.closesAt,
    this.photoPath,
  });

  RestaurantAccount copyWith({
    String? id,
    String? name,
    String? address,
    String? contact,
    ContactType? contactType,
    TimeOfDay? opensAt,
    TimeOfDay? closesAt,
    String? photoPath,
  }) {
    return RestaurantAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      contact: contact ?? this.contact,
      contactType: contactType ?? this.contactType,
      opensAt: opensAt ?? this.opensAt,
      closesAt: closesAt ?? this.closesAt,
      photoPath: photoPath ?? this.photoPath,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RestaurantAccount &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          address == other.address &&
          contact == other.contact &&
          contactType == other.contactType &&
          opensAt == other.opensAt &&
          closesAt == other.closesAt &&
          photoPath == other.photoPath;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      address.hashCode ^
      contact.hashCode ^
      contactType.hashCode ^
      opensAt.hashCode ^
      closesAt.hashCode ^
      photoPath.hashCode;
}
