import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../model/partner/order_models.dart';
import '../../Repository/partner/order_repository.dart';
import 'orders_view_model.dart';

/// ViewModel for Kitchen Display System Board.
class KitchenViewModel extends ChangeNotifier {
  final OrderRepository repository;

  StreamSubscription<List<Order>>? _subscription;

  ViewState _state = ViewState.loading;
  ViewState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<Order> _allOrders = [];
  int _selectedKitchenTab = 0; // 0 = Incoming, 1 = Preparing, 2 = Ready
  int get selectedKitchenTab => _selectedKitchenTab;

  KitchenViewModel({required this.repository}) {
    _subscribeToOrders();
  }

  void _subscribeToOrders() {
    _state = ViewState.loading;
    notifyListeners();

    _subscription = repository.watchOrders().listen(
      (orders) {
        _allOrders = orders;
        _state = ViewState.success;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (err) {
        _state = ViewState.error;
        _errorMessage = err.toString();
        notifyListeners();
      },
    );
  }

  void setKitchenTab(int index) {
    _selectedKitchenTab = index;
    notifyListeners();
  }

  // Counts for Kitchen Board Tabs
  int get incomingCount =>
      _allOrders.where((o) => o.status == OrderStatus.accepted).length;

  int get preparingCount =>
      _allOrders.where((o) => o.status == OrderStatus.preparing).length;

  int get readyCount =>
      _allOrders.where((o) => o.status == OrderStatus.ready).length;

  // Filtered & sorted kitchen orders for active tab
  List<Order> get activeKitchenOrders {
    OrderStatus targetStatus;
    if (_selectedKitchenTab == 0) {
      targetStatus = OrderStatus.accepted; // Incoming (accepted, not started)
    } else if (_selectedKitchenTab == 1) {
      targetStatus = OrderStatus.preparing;
    } else {
      targetStatus = OrderStatus.ready;
    }

    final filtered = _allOrders.where((o) => o.status == targetStatus).toList();

    // Sort by requested serving time, then creation time
    filtered.sort((a, b) {
      final aTime = a.requestedServingTimeStr ?? '';
      final bTime = b.requestedServingTimeStr ?? '';
      if (aTime.isNotEmpty && bTime.isNotEmpty) {
        final comp = aTime.compareTo(bTime);
        if (comp != 0) return comp;
      }
      return a.createdAt.compareTo(b.createdAt);
    });

    return filtered;
  }

  Future<bool> startPreparing(String orderId) async {
    return _performAction(
        () => repository.updateStatus(orderId, OrderStatus.preparing));
  }

  Future<bool> markReady(String orderId) async {
    return _performAction(
        () => repository.updateStatus(orderId, OrderStatus.ready));
  }

  Future<bool> markServed(String orderId) async {
    return _performAction(
        () => repository.updateStatus(orderId, OrderStatus.served));
  }

  Future<bool> _performAction(Future<Order> Function() action) async {
    try {
      await action();
      return true;
    } catch (e) {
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
