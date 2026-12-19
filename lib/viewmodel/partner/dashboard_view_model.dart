// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../model/partner/table_overview.dart';
import '../../Repository/partner/table_repository.dart';

enum ViewState { idle, loading, success, error }

class DashboardViewModel extends ChangeNotifier {
  final TableRepository _repository;
  StreamSubscription<List<TableOverview>>? _subscription;

  List<TableOverview> _tables = [];
  TableOverview? _selectedTable;

  ViewState _state = ViewState.loading;
  String? _errorMessage;

  DashboardViewModel({required TableRepository repository})
      : _repository = repository {
    _subscribe();
  }

  List<TableOverview> get tables => _tables;
  TableOverview? get selectedTable => _selectedTable;
  ViewState get state => _state;
  String? get errorMessage => _errorMessage;

  int get freeCount => _tables.where((t) => !t.isReserved).length;
  int get reservedCount => _tables.where((t) => t.isReserved).length;
  int get queueCount => _tables.fold(0, (sum, t) => sum + t.queueCount);

  void _subscribe() {
    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();

    _subscription?.cancel();
    _subscription = _repository.watchOverview().listen(
      (overviewList) {
        _tables = overviewList;
        _state = ViewState.success;
        _errorMessage = null;
        if (_selectedTable != null) {
          final updated =
              _tables.where((t) => t.table.id == _selectedTable!.table.id);
          _selectedTable = updated.isNotEmpty ? updated.first : null;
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

  void selectTable(TableOverview? table) {
    _selectedTable = table;
    notifyListeners();
  }

  Future<void> refresh() async {
    try {
      final list = await _repository.getOverview();
      _tables = list;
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
