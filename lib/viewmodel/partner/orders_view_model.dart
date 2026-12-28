import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../model/partner/pre_order.dart';
import '../../Repository/partner/order_repository.dart';

class OrdersViewModel extends ChangeNotifier {
  final OrderRepository _repository;
  StreamSubscription<List<PreOrder>>? _subscription;

  List<PreOrder> _preOrders = [];
  String? _expandedOrderId;

  bool _loading = true;
  bool get loading => _loading;

  void setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  String? _error;
  String? get error => _error;

  void setError(String? value) {
    _error = value;
    notifyListeners();
  }

  OrdersViewModel({required OrderRepository repository})
      : _repository = repository {
    _subscribe();
  }

  List<PreOrder> get preOrders => _preOrders;
  String? get expandedOrderId => _expandedOrderId;

  void toggleExpanded(String orderId) {
    if (_expandedOrderId == orderId) {
      _expandedOrderId = null;
    } else {
      _expandedOrderId = orderId;
    }
    notifyListeners();
  }

  void _subscribe() {
    setLoading(true);
    setError(null);

    _subscription?.cancel();
    _subscription = _repository.watchPreOrders().listen(
      (orders) {
        _preOrders = orders;
        if (_expandedOrderId != null &&
            !_preOrders.any((o) => o.id == _expandedOrderId)) {
          _expandedOrderId = null;
        }
        setError(null);
        setLoading(false);
      },
      onError: (e) {
        setError(e.toString().replaceAll('Exception: ', ''));
        setLoading(false);
      },
    );
  }

  Future<void> refresh() async {
    try {
      final list = await _repository.getPreOrders();
      _preOrders = list;
      setError(null);
      notifyListeners();
    } catch (e) {
      setError(e.toString().replaceAll('Exception: ', ''));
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
