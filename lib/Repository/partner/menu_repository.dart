import '../../model/partner/menu_models.dart';

abstract class MenuRepository {
  Stream<List<MenuCategory>> watchCategories();
  Stream<List<MenuItem>> watchItems();

  Future<List<MenuCategory>> getCategories();
  Future<List<MenuItem>> getItems();

  Future<void> addItem(MenuItem item);
  Future<void> updateItem(MenuItem item);
  Future<void> deleteItem(String id);
  Future<void> setAvailability(String itemId, ItemAvailability state);

  Future<void> addCategory(String name);
  Future<void> updateCategory(String id, String name, bool isVisible);
  Future<void> deleteCategory(String id);
  Future<void> reorderCategories(List<String> orderedIds);
}
