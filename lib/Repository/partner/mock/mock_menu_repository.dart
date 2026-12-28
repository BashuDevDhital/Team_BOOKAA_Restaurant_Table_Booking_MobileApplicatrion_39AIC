import 'dart:async';
import '../../../model/partner/menu_item.dart';
import '../menu_repository.dart';

class MockMenuRepository implements MenuRepository {
  final StreamController<List<MenuItem>> _controller =
      StreamController<List<MenuItem>>.broadcast();

  final List<MenuItem> _items = [];

  MockMenuRepository() {
    _initMockData();
  }

  void _initMockData() {
    _items.addAll(const [
      MenuItem(
        id: 'm1',
        name: 'Special Thakali Thali Set',
        description: 'Local rice, mutton curry, lentil, ghee & pickles',
        price: 650,
        photoPath: 'assets/images/img_12.png',
        isChefSpecial: true,
      ),
      MenuItem(
        id: 'm2',
        name: 'Steamed Chicken Momo',
        description: 'Handmade dumplings with spicy tomato chutney',
        price: 250,
        photoPath: 'assets/images/img_14.png',
        isChefSpecial: true,
      ),
      MenuItem(
        id: 'm3',
        name: 'Woodfired Margherita Pizza',
        description: 'San Marzano tomatoes, fresh mozzarella & basil',
        price: 750,
        photoPath: 'assets/images/img_8.png',
        isChefSpecial: false,
      ),
      MenuItem(
        id: 'm4',
        name: 'Chicken Sekuwa Platter',
        description: 'Charcoal grilled marinated chicken skewers',
        price: 450,
        photoPath: 'assets/images/img_19.png',
        isChefSpecial: true,
      ),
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
    await Future.delayed(const Duration(milliseconds: 400));
    return List<MenuItem>.from(_items);
  }

  @override
  Future<MenuItem> addItem(
    String name,
    int price, {
    String description = '',
    String? photoPath,
    bool isChefSpecial = false,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw Exception('Item name cannot be empty.');
    }
    if (price <= 0) {
      throw Exception('Price must be greater than Rs. 0.');
    }

    final newItem = MenuItem(
      id: 'm_${DateTime.now().millisecondsSinceEpoch}',
      name: trimmedName,
      description: description.trim(),
      price: price,
      photoPath: photoPath,
      isChefSpecial: isChefSpecial,
    );

    _items.add(newItem);
    _notify();

    return newItem;
  }
}
