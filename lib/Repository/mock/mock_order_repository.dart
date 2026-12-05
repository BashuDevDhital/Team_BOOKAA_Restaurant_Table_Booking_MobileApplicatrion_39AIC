import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../model/partner/order_models.dart';
import '../order_repository.dart';

/// Mock implementation of OrderRepository for Cloud Cafe.
class MockOrderRepository implements OrderRepository {
  final List<Order> _orders = [];
  final StreamController<List<Order>> _controller =
      StreamController<List<Order>>.broadcast();

  bool _hasStartedLiveDemo = false;

  MockOrderRepository() {
    _seedOrders();
  }

  void _seedOrders() {
    final now = DateTime.now();

    _orders.addAll([
      // 1. New Order (Can Accept - eSewa Paid)
      Order(
        id: 'OD-2041',
        bookingId: 'BK-1029',
        tableName: 'Table 3',
        customerName: 'Aayush Shrestha',
        customerPhone: '9801234567',
        guests: 4,
        items: const [
          OrderItem(
            name: 'Woodfired Margherita Pizza',
            quantity: 2,
            unitPrice: 750,
            variant: 'Medium',
            addOns: ['Extra Cheese'],
            specialInstructions: 'Less spicy, thin crust',
          ),
          OrderItem(
            name: 'Cappuccino',
            quantity: 2,
            unitPrice: 220,
            variant: 'Large',
            addOns: ['Extra Shot'],
          ),
        ],
        orderNote: 'Celebrating birthday dinner. Please bring candles with cake.',
        requestedServingType: RequestedServingType.atTime,
        requestedServingTimeStr: '7:45 PM',
        arrivalTime: '7:30 PM',
        status: OrderStatus.newOrder,
        paymentStatus: OrderPaymentStatus.successful,
        paymentMethod: 'eSewa',
        paymentReference: 'ESW-9012384',
        createdAt: now.subtract(const Duration(minutes: 5)),
        history: [
          OrderEvent(
            time: now.subtract(const Duration(minutes: 5)),
            text: 'Order placed by guest via app',
            actor: 'Customer',
          ),
          OrderEvent(
            time: now.subtract(const Duration(minutes: 4)),
            text: 'Payment of Rs. 1,940 confirmed via eSewa',
            actor: 'System',
          ),
        ],
      ),

      // 2. New Order (Pay at Restaurant)
      Order(
        id: 'OD-2042',
        bookingId: 'BK-1030',
        tableName: 'Table 1',
        customerName: 'Bishal Nepal',
        customerPhone: '9841234567',
        guests: 2,
        items: const [
          OrderItem(
            name: 'Organic Breakfast Bowl',
            quantity: 1,
            unitPrice: 550,
            specialInstructions: 'No peanuts - severe allergy',
          ),
          OrderItem(
            name: 'Iced Latte',
            quantity: 1,
            unitPrice: 250,
            variant: 'Large',
            addOns: ['Oat Milk'],
          ),
        ],
        requestedServingType: RequestedServingType.whenGuestsArrive,
        arrivalTime: '8:00 PM',
        status: OrderStatus.newOrder,
        paymentStatus: OrderPaymentStatus.payAtRestaurant,
        paymentMethod: 'Pay at Restaurant',
        createdAt: now.subtract(const Duration(minutes: 8)),
        history: [
          OrderEvent(
            time: now.subtract(const Duration(minutes: 8)),
            text: 'Order placed by guest (Pay at restaurant selected)',
            actor: 'Customer',
          ),
        ],
      ),

      // 3. New Order (Payment Pending - Cannot Accept until paid)
      Order(
        id: 'OD-2043',
        bookingId: 'BK-1031',
        tableName: 'Table 5',
        customerName: 'Pooja Sharma',
        customerPhone: '9812345678',
        guests: 3,
        items: const [
          OrderItem(
            name: 'Chicken Momo',
            quantity: 2,
            unitPrice: 320,
            variant: 'Steamed',
            addOns: ['Extra Spicy Achar'],
          ),
          OrderItem(
            name: 'Masala Chai',
            quantity: 3,
            unitPrice: 120,
          ),
        ],
        requestedServingType: RequestedServingType.withStarters,
        arrivalTime: '7:15 PM',
        status: OrderStatus.newOrder,
        paymentStatus: OrderPaymentStatus.pending,
        paymentMethod: 'Khalti',
        createdAt: now.subtract(const Duration(minutes: 12)),
        history: [
          OrderEvent(
            time: now.subtract(const Duration(minutes: 12)),
            text: 'Order placed, awaiting Khalti payment verification',
            actor: 'Customer',
          ),
        ],
      ),

      // 4. New Order (Payment Failed)
      Order(
        id: 'OD-2044',
        bookingId: 'BK-1032',
        tableName: 'Table 2',
        customerName: 'Rohan Karki',
        customerPhone: '9860123456',
        guests: 2,
        items: const [
          OrderItem(
            name: 'Woodfired Margherita Pizza',
            quantity: 1,
            unitPrice: 750,
            variant: 'Medium',
          ),
        ],
        status: OrderStatus.newOrder,
        paymentStatus: OrderPaymentStatus.failed,
        paymentMethod: 'Card',
        createdAt: now.subtract(const Duration(minutes: 18)),
        history: [
          OrderEvent(
            time: now.subtract(const Duration(minutes: 18)),
            text: 'Card payment transaction failed (Insufficient funds)',
            actor: 'System',
          ),
        ],
      ),

      // 5. Accepted Order (Not started in kitchen)
      Order(
        id: 'OD-2038',
        bookingId: 'BK-1025',
        tableName: 'Table 4',
        customerName: 'Sita Gurung',
        customerPhone: '9808765432',
        guests: 4,
        items: const [
          OrderItem(
            name: 'Woodfired Margherita Pizza',
            quantity: 2,
            unitPrice: 750,
            variant: 'Large',
          ),
          OrderItem(
            name: 'Masala Chai',
            quantity: 4,
            unitPrice: 120,
          ),
        ],
        requestedServingType: RequestedServingType.atTime,
        requestedServingTimeStr: '7:40 PM',
        arrivalTime: '7:15 PM',
        status: OrderStatus.accepted,
        paymentStatus: OrderPaymentStatus.successful,
        paymentMethod: 'eSewa',
        paymentReference: 'ESW-8812903',
        createdAt: now.subtract(const Duration(minutes: 25)),
        acceptedAt: now.subtract(const Duration(minutes: 20)),
        history: [
          OrderEvent(
            time: now.subtract(const Duration(minutes: 25)),
            text: 'Order placed by guest',
            actor: 'Customer',
          ),
          OrderEvent(
            time: now.subtract(const Duration(minutes: 20)),
            text: 'Order accepted by Receptionist',
            actor: 'Receptionist',
          ),
        ],
      ),

      // 6. Preparing Order
      Order(
        id: 'OD-2035',
        bookingId: 'BK-1021',
        tableName: 'Table 7',
        customerName: 'Anish Thapa',
        customerPhone: '9845678901',
        guests: 2,
        items: const [
          OrderItem(
            name: 'Chicken Momo',
            quantity: 2,
            unitPrice: 320,
            variant: 'Jhol',
            specialInstructions: 'Extra soup',
          ),
          OrderItem(
            name: 'Iced Latte',
            quantity: 2,
            unitPrice: 250,
            variant: 'Large',
          ),
        ],
        requestedServingType: RequestedServingType.whenGuestsArrive,
        arrivalTime: '7:00 PM',
        status: OrderStatus.preparing,
        paymentStatus: OrderPaymentStatus.successful,
        paymentMethod: 'Khalti',
        paymentReference: 'KHL-331029',
        createdAt: now.subtract(const Duration(minutes: 35)),
        acceptedAt: now.subtract(const Duration(minutes: 30)),
        preparingAt: now.subtract(const Duration(minutes: 20)),
        history: [
          OrderEvent(
            time: now.subtract(const Duration(minutes: 35)),
            text: 'Order placed by guest',
            actor: 'Customer',
          ),
          OrderEvent(
            time: now.subtract(const Duration(minutes: 30)),
            text: 'Order accepted by Receptionist',
            actor: 'Receptionist',
          ),
          OrderEvent(
            time: now.subtract(const Duration(minutes: 20)),
            text: 'Preparation started in Kitchen',
            actor: 'Kitchen Staff',
          ),
        ],
      ),

      // 7. Ready Order
      Order(
        id: 'OD-2032',
        bookingId: 'BK-1018',
        tableName: 'Table 6',
        customerName: 'Kiran Adhikari',
        customerPhone: '9811223344',
        guests: 5,
        items: const [
          OrderItem(
            name: 'Organic Breakfast Bowl',
            quantity: 3,
            unitPrice: 550,
          ),
          OrderItem(
            name: 'Cappuccino',
            quantity: 3,
            unitPrice: 220,
          ),
        ],
        status: OrderStatus.ready,
        paymentStatus: OrderPaymentStatus.successful,
        paymentMethod: 'eSewa',
        paymentReference: 'ESW-112093',
        createdAt: now.subtract(const Duration(minutes: 45)),
        acceptedAt: now.subtract(const Duration(minutes: 40)),
        preparingAt: now.subtract(const Duration(minutes: 30)),
        readyAt: now.subtract(const Duration(minutes: 10)),
        history: [
          OrderEvent(
            time: now.subtract(const Duration(minutes: 45)),
            text: 'Order placed by guest',
            actor: 'Customer',
          ),
          OrderEvent(
            time: now.subtract(const Duration(minutes: 10)),
            text: 'Marked ready for serving by Kitchen',
            actor: 'Kitchen Staff',
          ),
        ],
      ),

      // 8. Served Order
      Order(
        id: 'OD-2029',
        bookingId: 'BK-1015',
        tableName: 'Table 8',
        customerName: 'Sweta Joshi',
        customerPhone: '9866554433',
        guests: 2,
        items: const [
          OrderItem(
            name: 'Woodfired Margherita Pizza',
            quantity: 1,
            unitPrice: 750,
          ),
        ],
        status: OrderStatus.served,
        paymentStatus: OrderPaymentStatus.successful,
        paymentMethod: 'Card',
        createdAt: now.subtract(const Duration(minutes: 60)),
        acceptedAt: now.subtract(const Duration(minutes: 55)),
        preparingAt: now.subtract(const Duration(minutes: 45)),
        readyAt: now.subtract(const Duration(minutes: 25)),
        servedAt: now.subtract(const Duration(minutes: 15)),
        history: [
          OrderEvent(
            time: now.subtract(const Duration(minutes: 15)),
            text: 'Served to table by Waiter',
            actor: 'Staff',
          ),
        ],
      ),

      // 9. Completed Order
      Order(
        id: 'OD-2020',
        bookingId: 'BK-1002',
        tableName: 'Table 10',
        customerName: 'Pradeep Maharjan',
        customerPhone: '9800112233',
        guests: 4,
        items: const [
          OrderItem(
            name: 'Chicken Momo',
            quantity: 2,
            unitPrice: 320,
          ),
          OrderItem(
            name: 'Masala Chai',
            quantity: 4,
            unitPrice: 120,
          ),
        ],
        status: OrderStatus.completed,
        paymentStatus: OrderPaymentStatus.successful,
        paymentMethod: 'eSewa',
        createdAt: now.subtract(const Duration(hours: 2)),
        completedAt: now.subtract(const Duration(hours: 1)),
        history: [
          OrderEvent(
            time: now.subtract(const Duration(hours: 1)),
            text: 'Order completed and settled',
            actor: 'System',
          ),
        ],
      ),

      // 10. Cancelled Order
      Order(
        id: 'OD-2015',
        bookingId: 'BK-0995',
        tableName: 'Table 9',
        customerName: 'Salina Tamang',
        customerPhone: '9849988776',
        guests: 2,
        items: const [
          OrderItem(
            name: 'Organic Breakfast Bowl',
            quantity: 2,
            unitPrice: 550,
          ),
        ],
        status: OrderStatus.cancelled,
        paymentStatus: OrderPaymentStatus.refunded,
        paymentMethod: 'Khalti',
        cancelReason: 'Customer requested cancellation due to change of plans',
        rejectedByRestaurant: false,
        createdAt: now.subtract(const Duration(hours: 3)),
        history: [
          OrderEvent(
            time: now.subtract(const Duration(hours: 3)),
            text: 'Cancelled by guest (Refund issued)',
            actor: 'Customer',
          ),
        ],
      ),

      // 11. Order with an item that is NOW UNAVAILABLE
      Order(
        id: 'OD-2045',
        bookingId: 'BK-1035',
        tableName: 'Table 11',
        customerName: 'Yagya Prasad',
        customerPhone: '9803344556',
        guests: 3,
        items: const [
          OrderItem(
            name: 'Avocado Toast',
            quantity: 2,
            unitPrice: 480,
            isNowUnavailable: true, // Item became sold out after order
          ),
          OrderItem(
            name: 'Iced Latte',
            quantity: 3,
            unitPrice: 250,
          ),
        ],
        status: OrderStatus.newOrder,
        paymentStatus: OrderPaymentStatus.successful,
        paymentMethod: 'eSewa',
        createdAt: now.subtract(const Duration(minutes: 2)),
        history: [
          OrderEvent(
            time: now.subtract(const Duration(minutes: 2)),
            text: 'Order placed by guest',
            actor: 'Customer',
          ),
        ],
      ),

      // 12. Completed Order
      Order(
        id: 'OD-2010',
        bookingId: 'BK-0980',
        tableName: 'Table 12',
        customerName: 'Mani Raj',
        customerPhone: '9811998877',
        guests: 2,
        items: const [
          OrderItem(
            name: 'Woodfired Margherita Pizza',
            quantity: 1,
            unitPrice: 750,
          ),
        ],
        status: OrderStatus.completed,
        paymentStatus: OrderPaymentStatus.successful,
        paymentMethod: 'Card',
        createdAt: now.subtract(const Duration(hours: 4)),
        completedAt: now.subtract(const Duration(hours: 3)),
        history: [
          OrderEvent(
            time: now.subtract(const Duration(hours: 3)),
            text: 'Order completed',
            actor: 'System',
          ),
        ],
      ),
    ]);
  }

  void _notifyListeners() {
    if (!_controller.isClosed) {
      _controller.add(List.unmodifiable(_orders));
    }
  }

  @override
  Stream<List<Order>> watchOrders() {
    if (kDebugMode && !_hasStartedLiveDemo) {
      _hasStartedLiveDemo = true;
      // In debug mode, emit a brand-new order ~25s after first listen to demonstrate live incoming order event
      Timer(const Duration(seconds: 25), () {
        final now = DateTime.now();
        final brandNewOrder = Order(
          id: 'OD-2099',
          bookingId: 'BK-1088',
          tableName: 'Table 4',
          customerName: 'Sunil Gurung (Live Demo)',
          customerPhone: '9801999888',
          guests: 2,
          items: const [
            OrderItem(
              name: 'Specialty Cold Brew',
              quantity: 2,
              unitPrice: 280,
            ),
            OrderItem(
              name: 'Woodfired Margherita Pizza',
              quantity: 1,
              unitPrice: 750,
            ),
          ],
          requestedServingType: RequestedServingType.whenGuestsArrive,
          status: OrderStatus.newOrder,
          paymentStatus: OrderPaymentStatus.successful,
          paymentMethod: 'eSewa',
          paymentReference: 'ESW-LIVE-999',
          createdAt: now,
          history: [
            OrderEvent(
              time: now,
              text: 'New live incoming order received!',
              actor: 'Customer',
            ),
          ],
        );
        _orders.insert(0, brandNewOrder);
        _notifyListeners();
      });
    }

    // Immediately push current orders list
    Future.microtask(() => _notifyListeners());
    return _controller.stream;
  }

  @override
  Future<List<Order>> getOrders() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List.unmodifiable(_orders);
  }

  @override
  Future<Order> getOrder(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _orders.firstWhere(
      (o) => o.id == id,
      orElse: () => throw Exception('Order not found: $id'),
    );
  }

  @override
  Future<Order> acceptOrder(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final idx = _orders.indexWhere((o) => o.id == id);
    if (idx == -1) throw Exception('Order $id not found');

    final order = _orders[idx];
    if (!order.canAccept) {
      throw StateError(
          'Order $id cannot be accepted because payment is not completed or failed.');
    }

    final now = DateTime.now();
    final updatedHistory = List<OrderEvent>.from(order.history)
      ..add(OrderEvent(
        time: now,
        text: 'Accepted by Receptionist/Manager',
        actor: 'Receptionist',
      ));

    final updated = order.copyWith(
      status: OrderStatus.accepted,
      acceptedAt: now,
      history: updatedHistory,
    );

    _orders[idx] = updated;
    _notifyListeners();
    return updated;
  }

  @override
  Future<Order> rejectOrder(String id, String reason) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final idx = _orders.indexWhere((o) => o.id == id);
    if (idx == -1) throw Exception('Order $id not found');

    final order = _orders[idx];
    final now = DateTime.now();
    final updatedHistory = List<OrderEvent>.from(order.history)
      ..add(OrderEvent(
        time: now,
        text: 'Order rejected by restaurant: $reason',
        actor: 'Receptionist',
      ));

    final updated = order.copyWith(
      status: OrderStatus.cancelled,
      rejectedByRestaurant: true,
      cancelReason: reason,
      history: updatedHistory,
    );

    _orders[idx] = updated;
    _notifyListeners();
    return updated;
  }

  @override
  Future<Order> updateStatus(String id, OrderStatus newStatus) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final idx = _orders.indexWhere((o) => o.id == id);
    if (idx == -1) throw Exception('Order $id not found');

    final order = _orders[idx];
    final now = DateTime.now();

    // Validate status transition
    _validateTransition(order.status, newStatus);

    final updatedHistory = List<OrderEvent>.from(order.history)
      ..add(OrderEvent(
        time: now,
        text: 'Status updated to ${newStatus.label}',
        actor: newStatus == OrderStatus.preparing || newStatus == OrderStatus.ready
            ? 'Kitchen Staff'
            : 'Staff',
      ));

    final updated = order.copyWith(
      status: newStatus,
      acceptedAt: newStatus == OrderStatus.accepted ? now : order.acceptedAt,
      preparingAt: newStatus == OrderStatus.preparing ? now : order.preparingAt,
      readyAt: newStatus == OrderStatus.ready ? now : order.readyAt,
      servedAt: newStatus == OrderStatus.served ? now : order.servedAt,
      completedAt: newStatus == OrderStatus.completed ? now : order.completedAt,
      history: updatedHistory,
    );

    _orders[idx] = updated;
    _notifyListeners();
    return updated;
  }

  @override
  Future<Order> cancelOrder(String id, String reason) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final idx = _orders.indexWhere((o) => o.id == id);
    if (idx == -1) throw Exception('Order $id not found');

    final order = _orders[idx];
    final now = DateTime.now();
    final updatedHistory = List<OrderEvent>.from(order.history)
      ..add(OrderEvent(
        time: now,
        text: 'Order cancelled: $reason',
        actor: 'Staff',
      ));

    final updated = order.copyWith(
      status: OrderStatus.cancelled,
      cancelReason: reason,
      history: updatedHistory,
    );

    _orders[idx] = updated;
    _notifyListeners();
    return updated;
  }

  void _validateTransition(OrderStatus current, OrderStatus next) {
    if (next == OrderStatus.cancelled) return; // Can cancel from any active status

    switch (current) {
      case OrderStatus.newOrder:
        if (next != OrderStatus.accepted) {
          throw StateError('New order can only transition to Accepted or Cancelled.');
        }
        break;
      case OrderStatus.accepted:
        if (next != OrderStatus.preparing) {
          throw StateError('Accepted order can only transition to Preparing.');
        }
        break;
      case OrderStatus.preparing:
        if (next != OrderStatus.ready) {
          throw StateError('Preparing order can only transition to Ready.');
        }
        break;
      case OrderStatus.ready:
        if (next != OrderStatus.served) {
          throw StateError('Ready order can only transition to Served.');
        }
        break;
      case OrderStatus.served:
        if (next != OrderStatus.completed) {
          throw StateError('Served order can only transition to Completed.');
        }
        break;
      case OrderStatus.completed:
      case OrderStatus.cancelled:
        throw StateError('Cannot transition from a finalized order.');
    }
  }

  // TODO: Replace in-memory mock repository methods with ApiOrderRepository for Flask REST API.
}
