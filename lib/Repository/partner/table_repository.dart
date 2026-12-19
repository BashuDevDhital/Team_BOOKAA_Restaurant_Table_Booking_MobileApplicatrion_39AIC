import '../../model/partner/restaurant_table.dart';
import '../../model/partner/table_overview.dart';

abstract class TableRepository {
  Stream<List<TableOverview>> watchOverview();
  Future<List<TableOverview>> getOverview();
  Future<RestaurantTable> addTable(int number, int seats);
}
