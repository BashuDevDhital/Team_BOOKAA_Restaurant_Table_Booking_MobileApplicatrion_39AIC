import '../../model/partner/menu_item.dart';

abstract class MenuRepository {
  Stream<List<MenuItem>> watchMenu();
  Future<List<MenuItem>> getMenu();
  Future<MenuItem> addItem(
    String name,
    int price, {
    String description = '',
    String? photoPath,
    bool isChefSpecial = false,
  });
}
