import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../model/partner/order_models.dart';
import '../../Repository/partner/order_repository.dart';
import 'orders_view_model.dart';

/// ViewModel for Order Detail screen managing order actions and status updates.
class OrderDetailViewModel extends ChangeNotifier {
  final OrderRepository repository;
  final String orderId;

  StreamSubscription<List<Order>>? _subscription;

  ViewState _state = ViewState.loading;
  ViewState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Order? _order;
  Order? get order => _order;

  OrderDetailViewModel({
    required this.repository,
    required this.orderId,
  }) {
    _loadOrder();
  }

  void _loadOrder() {
    _state = ViewState.loading;
    notifyListeners();

    _subscription = repository.watchOrders().listen(
      (orders) {
        try {
          _order = orders.firstWhere((o) => o.id == orderId);
          _state = ViewState.success;
          _errorMessage = null;
        } catch (_) {
          _state = ViewState.error;
          _errorMessage = 'Order $orderId not found';
        }
        notifyListeners();
      },
      onError: (err) {
        _state = ViewState.error;
        _errorMessage = err.toString();
        notifyListeners();
      },
    );
  }

  Future<bool> acceptOrder() async {
    if (_order == null || !_order!.canAccept) return false;
    return _performAction(() => repository.acceptOrder(orderId));
  }

  Future<bool> rejectOrder(String reason) async {
    if (_order == null) return false;
    return _performAction(() => repository.rejectOrder(orderId, reason));
  }

  Future<bool> startPreparing() async {
    if (_order == null) return false;
    return _performAction(
        () => repository.updateStatus(orderId, OrderStatus.preparing));
  }

  Future<bool> markReady() async {
    if (_order == null) return false;
    return _performAction(
        () => repository.updateStatus(orderId, OrderStatus.ready));
  }

  Future<bool> markServed() async {
    if (_order == null) return false;
    return _performAction(
        () => repository.updateStatus(orderId, OrderStatus.served));
  }

  Future<bool> markCompleted() async {
    if (_order == null) return false;
    return _performAction(
        () => repository.updateStatus(orderId, OrderStatus.completed));
  }

  Future<bool> cancelOrder(String reason) async {
    if (_order == null) return false;
    return _performAction(() => repository.cancelOrder(orderId, reason));
  }

  Future<bool> _performAction(Future<Order> Function() action) async {
    try {
      _state = ViewState.loading;
      notifyListeners();
      final updated = await action();
      _order = updated;
      _state = ViewState.success;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _state = ViewState.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
