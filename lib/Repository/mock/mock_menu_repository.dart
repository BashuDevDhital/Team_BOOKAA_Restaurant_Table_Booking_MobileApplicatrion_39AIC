import 'dart:async';
import '../../model/partner/menu_models.dart';
import '../menu_repository.dart';

class MockMenuRepository implements MenuRepository {
  final List<MenuCategory> _categories = [];
  final List<MenuItem> _items = [];

  final StreamController<List<MenuCategory>> _categoryController =
      StreamController<List<MenuCategory>>.broadcast();
  final StreamController<List<MenuItem>> _itemController =
      StreamController<List<MenuItem>>.broadcast();

  MockMenuRepository() {
    _seedMenu();
  }

  void _seedMenu() {
    _categories.addAll([
      MenuCategory(id: 'cat_1', name: 'Coffee & Drinks', sortOrder: 0),
      MenuCategory(id: 'cat_2', name: 'Artisan Pizzas', sortOrder: 1),
      MenuCategory(id: 'cat_3', name: 'Breakfast Bowls', sortOrder: 2),
      MenuCategory(id: 'cat_4', name: 'Nepalese Momo', sortOrder: 3),
      MenuCategory(id: 'cat_5', name: 'Desserts', sortOrder: 4),
    ]);

    _items.addAll([
      // COFFEE
      const MenuItem(
        id: 'ITEM-101',
        categoryId: 'cat_1',
        name: 'Cappuccino',
        description: 'Rich espresso with steamed milk foam and cocoa dusting.',
        price: 220,
        prepTimeMinutes: 10,
        availability: ItemAvailability.available,
        variants: [
          MenuItemVariant(name: 'Medium', priceDelta: 0),
          MenuItemVariant(name: 'Large', priceDelta: 40),
        ],
        addOns: [
          MenuItemAddOn(name: 'Extra Shot', price: 50),
          MenuItemAddOn(name: 'Oat Milk', price: 60),
        ],
      ),
      const MenuItem(
        id: 'ITEM-102',
        categoryId: 'cat_1',
        name: 'Iced Latte',
        description: 'Chilled espresso poured over ice and cold fresh milk.',
        price: 250,
        prepTimeMinutes: 8,
        availability: ItemAvailability.available,
        variants: [
          MenuItemVariant(name: 'Medium', priceDelta: 0),
          MenuItemVariant(name: 'Large', priceDelta: 50),
        ],
      ),
      const MenuItem(
        id: 'ITEM-103',
        categoryId: 'cat_1',
        name: 'Masala Chai',
        description: 'Traditional Nepalese milk tea spiced with ginger and cardamom.',
        price: 120,
        prepTimeMinutes: 10,
        availability: ItemAvailability.available,
      ),
      const MenuItem(
        id: 'ITEM-104',
        categoryId: 'cat_1',
        name: 'Specialty Cold Brew',
        description: '12-hour slow steeped single origin Arabica coffee.',
        price: 280,
        prepTimeMinutes: 5,
        availability: ItemAvailability.available,
      ),

      // PIZZA
      const MenuItem(
        id: 'ITEM-105',
        categoryId: 'cat_2',
        name: 'Woodfired Margherita Pizza',
        description: 'San Marzano tomato sauce, fresh mozzarella, and fresh basil.',
        price: 750,
        prepTimeMinutes: 20,
        availability: ItemAvailability.available,
        variants: [
          MenuItemVariant(name: 'Medium', priceDelta: 0),
          MenuItemVariant(name: 'Large', priceDelta: 200),
        ],
        addOns: [
          MenuItemAddOn(name: 'Extra Cheese', price: 100),
          MenuItemAddOn(name: 'Jalapenos', price: 60),
        ],
      ),
      const MenuItem(
        id: 'ITEM-106',
        categoryId: 'cat_2',
        name: 'Spicy Chicken Pizza',
        description: 'Tandoori marinated chicken, bell peppers, onions, and red paprika.',
        price: 850,
        prepTimeMinutes: 22,
        availability: ItemAvailability.available,
      ),
      const MenuItem(
        id: 'ITEM-107',
        categoryId: 'cat_2',
        name: 'Truffle Mushroom Pizza',
        description: 'Wild mushrooms, truffle cream oil, thyme, and aged parmesan.',
        price: 950,
        prepTimeMinutes: 22,
        availability: ItemAvailability.soldOut, // Sold out item demo
      ),

      // BREAKFAST BOWLS
      const MenuItem(
        id: 'ITEM-108',
        categoryId: 'cat_3',
        name: 'Organic Breakfast Bowl',
        description: 'Greek yogurt, homemade granola, organic honey, and fresh berries.',
        price: 550,
        prepTimeMinutes: 12,
        availability: ItemAvailability.available,
        scheduleWindow: 'Breakfast',
      ),
      const MenuItem(
        id: 'ITEM-109',
        categoryId: 'cat_3',
        name: 'Avocado Toast & Poached Egg',
        description: 'Sourdough toast topped with smashed avocado, poached egg, and chili flakes.',
        price: 480,
        prepTimeMinutes: 15,
        availability: ItemAvailability.unavailable, // Item became unavailable
        scheduleWindow: 'Breakfast',
      ),

      // MOMO
      const MenuItem(
        id: 'ITEM-110',
        categoryId: 'cat_4',
        name: 'Chicken Momo',
        description: 'Hand-crafted chicken dumplings served with spicy sesame chutney.',
        price: 320,
        prepTimeMinutes: 18,
        availability: ItemAvailability.available,
        variants: [
          MenuItemVariant(name: 'Steamed', priceDelta: 0),
          MenuItemVariant(name: 'Fried', priceDelta: 30),
          MenuItemVariant(name: 'Jhol', priceDelta: 50),
        ],
      ),
      const MenuItem(
        id: 'ITEM-111',
        categoryId: 'cat_4',
        name: 'Buff Momo',
        description: 'Spiced minced buffalo meat dumplings with tomato achar.',
        price: 300,
        prepTimeMinutes: 18,
        availability: ItemAvailability.available,
      ),
      const MenuItem(
        id: 'ITEM-112',
        categoryId: 'cat_4',
        name: 'Veg Paneer Momo',
        description: 'Fresh paneer and garden vegetable dumplings.',
        price: 280,
        prepTimeMinutes: 18,
        availability: ItemAvailability.available,
      ),

      // DESSERTS
      const MenuItem(
        id: 'ITEM-113',
        categoryId: 'cat_5',
        name: 'Warm Chocolate Lava Cake',
        description: 'Molten chocolate cake served with vanilla bean gelato.',
        price: 380,
        prepTimeMinutes: 15,
        availability: ItemAvailability.available,
      ),
      const MenuItem(
        id: 'ITEM-114',
        categoryId: 'cat_5',
        name: 'Classic Tiramisu',
        description: 'Savoiardi ladyfingers soaked in espresso with mascarpone cream.',
        price: 420,
        prepTimeMinutes: 5,
        availability: ItemAvailability.available,
      ),
    ]);
  }

  void _notifyCategories() {
    if (!_categoryController.isClosed) {
      _categoryController.add(List.unmodifiable(_categories));
    }
  }

  void _notifyItems() {
    if (!_itemController.isClosed) {
      _itemController.add(List.unmodifiable(_items));
    }
  }

  @override
  Stream<List<MenuCategory>> watchCategories() {
    Future.microtask(() => _notifyCategories());
    return _categoryController.stream;
  }

  @override
  Stream<List<MenuItem>> watchItems() {
    Future.microtask(() => _notifyItems());
    return _itemController.stream;
  }

  @override
  Future<List<MenuCategory>> getCategories() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_categories);
  }

  @override
  Future<List<MenuItem>> getItems() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_items);
  }

  @override
  Future<void> addItem(MenuItem item) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _items.add(item);
    _notifyItems();
  }

  @override
  Future<void> updateItem(MenuItem item) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final idx = _items.indexWhere((i) => i.id == item.id);
    if (idx != -1) {
      _items[idx] = item;
      _notifyItems();
    }
  }

  @override
  Future<void> deleteItem(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _items.removeWhere((i) => i.id == id);
    _notifyItems();
  }

  @override
  Future<void> setAvailability(String itemId, ItemAvailability state) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final idx = _items.indexWhere((i) => i.id == itemId);
    if (idx != -1) {
      _items[idx] = _items[idx].copyWith(availability: state);
      _notifyItems();
    }
  }

  @override
  Future<void> addCategory(String name) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final id = 'cat_${DateTime.now().millisecondsSinceEpoch}';
    _categories.add(MenuCategory(
      id: id,
      name: name,
      sortOrder: _categories.length,
    ));
    _notifyCategories();
  }

  @override
  Future<void> updateCategory(String id, String name, bool isVisible) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final idx = _categories.indexWhere((c) => c.id == id);
    if (idx != -1) {
      _categories[idx].name = name;
      _categories[idx].isVisible = isVisible;
      _notifyCategories();
    }
  }

  @override
  Future<void> deleteCategory(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _categories.removeWhere((c) => c.id == id);
    _items.removeWhere((i) => i.categoryId == id);
    _notifyCategories();
    _notifyItems();
  }

  @override
  Future<void> reorderCategories(List<String> orderedIds) async {
    await Future.delayed(const Duration(milliseconds: 300));
    for (int i = 0; i < orderedIds.length; i++) {
      final idx = _categories.indexWhere((c) => c.id == orderedIds[i]);
      if (idx != -1) {
        _categories[idx].sortOrder = i;
      }
    }
    _categories.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    _notifyCategories();
  }

  // TODO: Replace mock menu repository implementation with ApiMenuRepository for Flask REST API.
}
