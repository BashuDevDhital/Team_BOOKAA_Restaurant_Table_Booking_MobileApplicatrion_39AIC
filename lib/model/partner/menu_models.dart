import 'package:flutter/material.dart';

/// Operational availability state for menu items.
enum ItemAvailability { available, unavailable, soldOut }

extension ItemAvailabilityExtension on ItemAvailability {
  String get label {
    switch (this) {
      case ItemAvailability.available:
        return 'Available';
      case ItemAvailability.unavailable:
        return 'Unavailable';
      case ItemAvailability.soldOut:
        return 'Sold Out';
    }
  }

  Color get color {
    switch (this) {
      case ItemAvailability.available:
        return const Color(0xFF2E9B5A); // Green
      case ItemAvailability.unavailable:
        return const Color(0xFF7A756C); // Gray
      case ItemAvailability.soldOut:
        return const Color(0xFFD92D20); // Red
    }
  }

  Color get tint {
    switch (this) {
      case ItemAvailability.available:
        return const Color(0xFFE4EFE4);
      case ItemAvailability.unavailable:
        return const Color(0xFFEDEDF0);
      case ItemAvailability.soldOut:
        return const Color(0xFFFEE4E2);
    }
  }
}

/// Menu category model.
class MenuCategory {
  final String id;
  String name;
  int sortOrder;
  bool isVisible;

  MenuCategory({
    required this.id,
    required this.name,
    required this.sortOrder,
    this.isVisible = true,
  });

  MenuCategory copyWith({
    String? id,
    String? name,
    int? sortOrder,
    bool? isVisible,
  }) {
    return MenuCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      isVisible: isVisible ?? this.isVisible,
    );
  }
}

/// Variant selection option (e.g. "Large", "Jhol").
class MenuItemVariant {
  final String name;
  final int priceDelta;

  const MenuItemVariant({
    required this.name,
    this.priceDelta = 0,
  });

  Map<String, dynamic> toJson() => {'name': name, 'priceDelta': priceDelta};

  factory MenuItemVariant.fromJson(Map<String, dynamic> json) =>
      MenuItemVariant(
        name: json['name'] as String,
        priceDelta: json['priceDelta'] as int? ?? 0,
      );
}

/// Add-on option (e.g. "Extra Shot", "Extra Cheese").
class MenuItemAddOn {
  final String name;
  final int price;

  const MenuItemAddOn({
    required this.name,
    required this.price,
  });

  Map<String, dynamic> toJson() => {'name': name, 'price': price};

  factory MenuItemAddOn.fromJson(Map<String, dynamic> json) => MenuItemAddOn(
        name: json['name'] as String,
        price: json['price'] as int,
      );
}

/// Primary MenuItem domain model.
class MenuItem {
  final String id;
  final String categoryId;
  final String name;
  final String description;
  final int price;
  final String? imagePath;
  final int prepTimeMinutes;
  final ItemAvailability availability;
  final List<MenuItemVariant> variants;
  final List<MenuItemAddOn> addOns;
  final String? scheduleWindow; // e.g. "Breakfast", "Lunch", "Dinner"

  const MenuItem({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    this.imagePath,
    this.prepTimeMinutes = 15,
    this.availability = ItemAvailability.available,
    this.variants = const [],
    this.addOns = const [],
    this.scheduleWindow,
  });

  bool get isOrderable => availability == ItemAvailability.available;

  MenuItem copyWith({
    String? id,
    String? categoryId,
    String? name,
    String? description,
    int? price,
    String? imagePath,
    int? prepTimeMinutes,
    ItemAvailability? availability,
    List<MenuItemVariant>? variants,
    List<MenuItemAddOn>? addOns,
    String? scheduleWindow,
  }) {
    return MenuItem(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imagePath: imagePath ?? this.imagePath,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      availability: availability ?? this.availability,
      variants: variants ?? this.variants,
      addOns: addOns ?? this.addOns,
      scheduleWindow: scheduleWindow ?? this.scheduleWindow,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'categoryId': categoryId,
        'name': name,
        'description': description,
        'price': price,
        'imagePath': imagePath,
        'prepTimeMinutes': prepTimeMinutes,
        'availability': availability.index,
        'variants': variants.map((e) => e.toJson()).toList(),
        'addOns': addOns.map((e) => e.toJson()).toList(),
        'scheduleWindow': scheduleWindow,
      };

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json['id'] as String,
        categoryId: json['categoryId'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        price: json['price'] as int,
        imagePath: json['imagePath'] as String?,
        prepTimeMinutes: json['prepTimeMinutes'] as int? ?? 15,
        availability: ItemAvailability.values[json['availability'] as int],
        variants: (json['variants'] as List? ?? [])
            .map((e) => MenuItemVariant.fromJson(e as Map<String, dynamic>))
            .toList(),
        addOns: (json['addOns'] as List? ?? [])
            .map((e) => MenuItemAddOn.fromJson(e as Map<String, dynamic>))
            .toList(),
        scheduleWindow: json['scheduleWindow'] as String?,
      );
}
