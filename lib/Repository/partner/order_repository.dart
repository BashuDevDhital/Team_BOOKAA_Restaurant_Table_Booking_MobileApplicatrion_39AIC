import '../../model/partner/order_models.dart';

/// Abstract interface for Order Repository.
abstract class OrderRepository {
  /// Stream of orders for real-time live updates.
  Stream<List<Order>> watchOrders();

  /// Fetches current orders list.
  Future<List<Order>> getOrders();

  /// Fetches single order details by ID.
  Future<Order> getOrder(String id);

  /// Accepts a new incoming order.
  Future<Order> acceptOrder(String id);

  /// Rejects a new incoming order with reason.
  Future<Order> rejectOrder(String id, String reason);

  /// Updates operational status (e.g. preparing, ready, served, completed).
  Future<Order> updateStatus(String id, OrderStatus status);

  /// Cancels an order with reason.
  Future<Order> cancelOrder(String id, String reason);
}
