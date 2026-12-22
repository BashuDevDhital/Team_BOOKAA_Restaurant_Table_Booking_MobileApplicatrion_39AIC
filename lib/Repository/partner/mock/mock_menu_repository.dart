import 'dart:async';
import '../../../model/partner/menu_item.dart';
import '../menu_repository.dart';

// In a real system, customers see this menu when they pre-order.
class MockMenuRepository implements MenuRepository {
  final StreamController<List<MenuItem>> _controller =
      StreamController<List<MenuItem>>.broadcast();

  final List<MenuItem> _items = [];

  MockMenuRepository() {
    _initMockData();
  }

  void _initMockData() {
    _items.addAll(const [
      MenuItem(id: 'm1', name: 'Woodfired Margherita Pizza', price: 750),
      MenuItem(id: 'm2', name: 'Iced Latte', price: 320),
      MenuItem(id: 'm3', name: 'Garlic Bread', price: 280),
      MenuItem(id: 'm4', name: 'Chicken Momo (Steamed)', price: 280),
      MenuItem(id: 'm5', name: 'Veg Thukpa', price: 350),
      MenuItem(id: 'm6', name: 'Masala Chai', price: 120),
      MenuItem(id: 'm7', name: 'Chocolate Brownie', price: 260),
    ]);
  }

  void _notify() {
    if (!_controller.isClosed) {
      _controller.add(List<MenuItem>.from(_items));
    }
  }

  @override
  Stream<List<MenuItem>> watchMenu() async* {
    yield List<MenuItem>.from(_items);
    yield* _controller.stream;
  }

  @override
  Future<List<MenuItem>> getMenu() async {
    // TODO: Replace 400ms delay with backend API call
    await Future.delayed(const Duration(milliseconds: 400));
    return List<MenuItem>.from(_items);
  }

  @override
  Future<MenuItem> addItem(String name, int price) async {
    // TODO: Replace 400ms delay with backend API call
    await Future.delayed(const Duration(milliseconds: 400));

    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw Exception('Item name cannot be empty.');
    }
    if (price <= 0) {
      throw Exception('Price must be greater than Rs. 0.');
    }

    final exists = _items.any(
      (item) => item.name.trim().toLowerCase() == trimmedName.toLowerCase(),
    );
    if (exists) {
      throw Exception('Menu item "$trimmedName" already exists.');
    }

    final newItem = MenuItem(
      id: 'm_${DateTime.now().millisecondsSinceEpoch}',
      name: trimmedName,
      price: price,
    );

    _items.add(newItem);
    _notify();

    return newItem;
  }
}
