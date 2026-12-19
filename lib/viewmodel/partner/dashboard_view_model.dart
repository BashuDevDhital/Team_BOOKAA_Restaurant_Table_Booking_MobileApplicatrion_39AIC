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
        _tables = List<TableOverview>.from(overviewList)
          ..sort((a, b) => a.table.number.compareTo(b.table.number));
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

  Future<String?> addTable(String numberStr, String seatsStr) async {
    final numTrimmed = numberStr.trim();
    final seatsTrimmed = seatsStr.trim();

    if (numTrimmed.isEmpty) {
      return 'Table number is required';
    }
    final number = int.tryParse(numTrimmed);
    if (number == null || number <= 0) {
      return 'Table number must be a positive integer';
    }

    if (seatsTrimmed.isEmpty) {
      return 'Number of seats is required';
    }
    final seats = int.tryParse(seatsTrimmed);
    if (seats == null || seats < 1 || seats > 20) {
      return 'Seats must be between 1 and 20';
    }

    try {
      await _repository.addTable(number, seats);
      return null;
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  Future<String?> removeTable(String tableId) async {
    try {
      await _repository.removeTable(tableId);
      return null;
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  Future<void> refresh() async {
    try {
      final list = await _repository.getOverview();
      _tables = List<TableOverview>.from(list)
        ..sort((a, b) => a.table.number.compareTo(b.table.number));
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
