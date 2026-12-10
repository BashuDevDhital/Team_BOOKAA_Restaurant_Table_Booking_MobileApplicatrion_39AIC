import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../model/partner/order_models.dart';
import '../../Repository/partner/order_repository.dart';

enum ViewState { idle, loading, success, error }

/// ViewModel for Orders Tab screen managing filtering, search, and live updates.
class OrdersViewModel extends ChangeNotifier {
  final OrderRepository repository;

  StreamSubscription<List<Order>>? _ordersSubscription;
  Timer? _debounceTimer;

  ViewState _state = ViewState.loading;
  ViewState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<Order> _allOrders = [];

  // Filtering state
  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  OrderStatus _selectedTabStatus = OrderStatus.newOrder;
  OrderStatus get selectedTabStatus => _selectedTabStatus;

  OrderFilter _filter = const OrderFilter(dateFilter: 'today');
  OrderFilter get filter => _filter;

  // One-time consumable event for new incoming order alerts
  Order? _latestNewOrderEvent;
  Order? get latestNewOrderEvent => _latestNewOrderEvent;

  void consumeNewOrderEvent() {
    _latestNewOrderEvent = null;
  }

  OrdersViewModel({required this.repository}) {
    _subscribeToOrders();
  }

  void _subscribeToOrders() {
    _state = ViewState.loading;
    notifyListeners();

    _ordersSubscription = repository.watchOrders().listen(
      (ordersList) {
        // Detect if a brand new order arrived
        if (_allOrders.isNotEmpty && ordersList.length > _allOrders.length) {
          try {
            final newOrder = ordersList.firstWhere(
              (o) => o.status == OrderStatus.newOrder &&
                  !_allOrders.any((existing) => existing.id == o.id),
            );
            _latestNewOrderEvent = newOrder;
          } catch (_) {}
        }

        _allOrders = ordersList;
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

  // Summary Counts
  int get newCount =>
      _allOrders.where((o) => o.status == OrderStatus.newOrder).length;

  int get preparingCount =>
      _allOrders.where((o) => o.status == OrderStatus.preparing).length;

  int get readyCount =>
      _allOrders.where((o) => o.status == OrderStatus.ready).length;

  int countForStatusTab(OrderStatus tabStatus) {
    if (tabStatus == OrderStatus.completed) {
      return _allOrders
          .where((o) =>
              o.status == OrderStatus.completed ||
              o.status == OrderStatus.served)
          .length;
    }
    return _allOrders.where((o) => o.status == tabStatus).length;
  }

  // Filtered orders getter
  List<Order> get filteredOrders {
    return _allOrders.where((o) {
      // Tab status match
      if (_selectedTabStatus == OrderStatus.completed) {
        if (o.status != OrderStatus.completed && o.status != OrderStatus.served) {
          return false;
        }
      } else {
        if (o.status != _selectedTabStatus) return false;
      }

      // Search Query
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        final matchId = o.id.toLowerCase().contains(q);
        final matchCustomer = o.customerName.toLowerCase().contains(q);
        final matchBooking = o.bookingId.toLowerCase().contains(q);
        final matchTable = o.tableName.toLowerCase().contains(q);

        if (!matchId && !matchCustomer && !matchBooking && !matchTable) {
          return false;
        }
      }

      // Filter sheet booking ID match
      if (_filter.bookingId != null && _filter.bookingId!.trim().isNotEmpty) {
        if (!o.bookingId
            .toLowerCase()
            .contains(_filter.bookingId!.trim().toLowerCase())) {
          return false;
        }
      }

      // Filter sheet date match
      if (_filter.dateFilter == 'today') {
        final now = DateTime.now();
        if (o.createdAt.year != now.year ||
            o.createdAt.month != now.month ||
            o.createdAt.day != now.day) {
          return false;
        }
      } else if (_filter.dateFilter == 'tomorrow') {
        final tomorrow = DateTime.now().add(const Duration(days: 1));
        if (o.createdAt.year != tomorrow.year ||
            o.createdAt.month != tomorrow.month ||
            o.createdAt.day != tomorrow.day) {
          return false;
        }
      } else if (_filter.dateFilter == 'specific' &&
          _filter.specificDate != null) {
        final sp = _filter.specificDate!;
        if (o.createdAt.year != sp.year ||
            o.createdAt.month != sp.month ||
            o.createdAt.day != sp.day) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  // Debounced search query
  void setSearchQuery(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _searchQuery = query;
      notifyListeners();
    });
  }

  void setSelectedTabStatus(OrderStatus tabStatus) {
    _selectedTabStatus = tabStatus;
    notifyListeners();
  }

  void applyFilter(OrderFilter newFilter) {
    _filter = newFilter;
    notifyListeners();
  }

  void clearFilter() {
    _filter = const OrderFilter(dateFilter: 'all');
    _searchQuery = '';
    notifyListeners();
  }

  Future<bool> acceptOrder(String id) async {
    try {
      await repository.acceptOrder(id);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> rejectOrder(String id, String reason) async {
    try {
      await repository.rejectOrder(id, reason);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> refresh() async {
    try {
      _state = ViewState.loading;
      notifyListeners();
      final freshList = await repository.getOrders();
      _allOrders = freshList;
      _state = ViewState.success;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _state = ViewState.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _ordersSubscription?.cancel();
    _debounceTimer?.cancel();
    super.dispose();
  }
}
