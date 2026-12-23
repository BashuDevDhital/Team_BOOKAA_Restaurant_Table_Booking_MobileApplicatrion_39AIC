import '../../model/partner/pre_order.dart';

abstract class OrderRepository {
  Stream<List<PreOrder>> watchPreOrders();
  Future<List<PreOrder>> getPreOrders();
}
