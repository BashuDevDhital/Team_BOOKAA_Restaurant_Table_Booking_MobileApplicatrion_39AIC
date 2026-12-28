import 'package:flutter/material.dart';

enum ContactType { email, phone }

const List<String> restaurantCategories = [
  'Fine Dining',
  'Cafes',
  'Family Dining',
  'Fast Food',
  'Celebrations',
];

@immutable
class RestaurantAccount {
  final String id;
  final String name;
  final String category;
  final String cuisine;
  final String address;
  final String contact;
  final ContactType contactType;
  final TimeOfDay opensAt;
  final TimeOfDay closesAt;
  final String tagline;
  final String description;
  final String speciality;
  final String? photoPath;
  final List<String> photos;

  const RestaurantAccount({
    required this.id,
    required this.name,
    this.category = 'Fine Dining',
    this.cuisine = 'CASUAL DINING',
    required this.address,
    required this.contact,
    required this.contactType,
    required this.opensAt,
    required this.closesAt,
    this.tagline = '',
    this.description = '',
    this.speciality = '',
    this.photoPath,
    this.photos = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'cuisine': cuisine,
      'address': address,
      'contact': contact,
      'contactType': contactType.name,
      'opensAt': {'hour': opensAt.hour, 'minute': opensAt.minute},
      'closesAt': {'hour': closesAt.hour, 'minute': closesAt.minute},
      'tagline': tagline,
      'description': description,
      'speciality': speciality,
      'photoPath': photoPath,
      'photos': photos,
    };
  }

  factory RestaurantAccount.fromMap(Map<String, dynamic> map) {
    ContactType type = ContactType.email;
    if (map['contactType'] == 'phone') {
      type = ContactType.phone;
    }

    TimeOfDay parseTime(dynamic timeData, TimeOfDay fallback) {
      if (timeData is Map) {
        return TimeOfDay(
          hour: (timeData['hour'] as num?)?.toInt() ?? fallback.hour,
          minute: (timeData['minute'] as num?)?.toInt() ?? fallback.minute,
        );
      }
      return fallback;
    }

    List<String> parsePhotos(dynamic photosData) {
      if (photosData is List) {
        return photosData.map((e) => e.toString()).toList();
      }
      return [];
    }

    return RestaurantAccount(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      category: map['category'] as String? ?? 'Fine Dining',
      cuisine: map['cuisine'] as String? ?? 'CASUAL DINING',
      address: map['address'] as String? ?? '',
      contact: map['contact'] as String? ?? '',
      contactType: type,
      opensAt: parseTime(map['opensAt'], const TimeOfDay(hour: 10, minute: 0)),
      closesAt: parseTime(map['closesAt'], const TimeOfDay(hour: 22, minute: 0)),
      tagline: map['tagline'] as String? ?? '',
      description: map['description'] as String? ?? '',
      speciality: map['speciality'] as String? ?? '',
      photoPath: map['photoPath'] as String?,
      photos: parsePhotos(map['photos']),
    );
  }

  RestaurantAccount copyWith({
    String? id,
    String? name,
    String? category,
    String? cuisine,
    String? address,
    String? contact,
    ContactType? contactType,
    TimeOfDay? opensAt,
    TimeOfDay? closesAt,
    String? tagline,
    String? description,
    String? speciality,
    String? photoPath,
    List<String>? photos,
  }) {
    return RestaurantAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      cuisine: cuisine ?? this.cuisine,
      address: address ?? this.address,
      contact: contact ?? this.contact,
      contactType: contactType ?? this.contactType,
      opensAt: opensAt ?? this.opensAt,
      closesAt: closesAt ?? this.closesAt,
      tagline: tagline ?? this.tagline,
      description: description ?? this.description,
      speciality: speciality ?? this.speciality,
      photoPath: photoPath ?? this.photoPath,
      photos: photos ?? this.photos,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RestaurantAccount &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          category == other.category &&
          cuisine == other.cuisine &&
          address == other.address &&
          contact == other.contact &&
          contactType == other.contactType &&
          opensAt == other.opensAt &&
          closesAt == other.closesAt &&
          tagline == other.tagline &&
          description == other.description &&
          speciality == other.speciality &&
          photoPath == other.photoPath;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      category.hashCode ^
      cuisine.hashCode ^
      address.hashCode ^
      contact.hashCode ^
      contactType.hashCode ^
      opensAt.hashCode ^
      closesAt.hashCode ^
      tagline.hashCode ^
      description.hashCode ^
      speciality.hashCode ^
      photoPath.hashCode;
}
