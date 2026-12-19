// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../model/partner/pre_order.dart';
import '../../Repository/partner/order_repository.dart';

enum ViewState { idle, loading, success, error }

class OrdersViewModel extends ChangeNotifier {
  final OrderRepository _repository;
  StreamSubscription<List<PreOrder>>? _subscription;

  List<PreOrder> _preOrders = [];
  String? _expandedOrderId;

  ViewState _state = ViewState.loading;
  String? _errorMessage;

  OrdersViewModel({required OrderRepository repository})
      : _repository = repository {
    _subscribe();
  }

  List<PreOrder> get preOrders => _preOrders;
  String? get expandedOrderId => _expandedOrderId;
  ViewState get state => _state;
  String? get errorMessage => _errorMessage;

  void toggleExpanded(String orderId) {
    if (_expandedOrderId == orderId) {
      _expandedOrderId = null;
    } else {
      _expandedOrderId = orderId;
    }
    notifyListeners();
  }

  void _subscribe() {
    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();

    _subscription?.cancel();
    _subscription = _repository.watchPreOrders().listen(
      (orders) {
        _preOrders = orders;
        _state = ViewState.success;
        _errorMessage = null;
        if (_expandedOrderId != null &&
            !_preOrders.any((o) => o.id == _expandedOrderId)) {
          _expandedOrderId = null;
        }
        notifyListeners();
      },
      onError: (error) {
        _state = ViewState.error;
        _errorMessage = error.toString().replaceAll('Exception: ', '');
        notifyListeners();
      },
    );
  }

  Future<void> refresh() async {
    try {
      final list = await _repository.getPreOrders();
      _preOrders = list;
      _state = ViewState.success;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _state = ViewState.error;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<void> retry() async {
    _subscribe();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
