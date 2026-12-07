import 'package:flutter/foundation.dart';
import '../../model/partner/queue_models.dart';
import '../../repository/queue_repository.dart';
import '../../view/Authenciation/Partner/tables/table_models.dart';
import 'orders_view_model.dart';

/// ViewModel managing Walk-in guest seating, live table suggestions, and queue redirection.
class WalkInViewModel extends ChangeNotifier {
  final QueueRepository queueRepository;

  ViewState _state = ViewState.idle;
  ViewState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  int _partySize = 2;
  int get partySize => _partySize;

  int _stayDurationMinutes = 90; // 60, 90, 120
  int get stayDurationMinutes => _stayDurationMinutes;

  int _seatMode = 0; // 0 = Seat now, 1 = Pick time
  int get seatMode => _seatMode;

  RestaurantTable? _selectedTable;
  RestaurantTable? get selectedTable => _selectedTable;

  WalkInViewModel({required this.queueRepository});

  void setPartySize(int size) {
    if (size >= 1 && size <= 20) {
      _partySize = size;
      _autoSelectBestFitTable();
      notifyListeners();
    }
  }

  void setStayDuration(int minutes) {
    _stayDurationMinutes = minutes;
    notifyListeners();
  }

  void setSeatMode(int mode) {
    _seatMode = mode;
    notifyListeners();
  }

  void setSelectedTable(RestaurantTable table) {
    _selectedTable = table;
    notifyListeners();
  }

  // Live compatible available tables from TableRepository
  List<RestaurantTable> get availableCompatibleTables {
    final repoTables = TableRepository.instance.tables;
    return repoTables
        .where((t) =>
            t.status == TableStatus.available && t.capacity >= _partySize)
        .toList()
      ..sort((a, b) => a.capacity.compareTo(b.capacity));
  }

  // Best fit table (smallest capacity >= partySize)
  RestaurantTable? get bestFitTable {
    final compatible = availableCompatibleTables;
    return compatible.isNotEmpty ? compatible.first : null;
  }

  void _autoSelectBestFitTable() {
    _selectedTable = bestFitTable;
  }

  Future<bool> seatGuestsNow({
    required String name,
    required String phone,
  }) async {
    final target = _selectedTable ?? bestFitTable;
    if (target == null) {
      _state = ViewState.error;
      _errorMessage = 'No compatible table available right now.';
      notifyListeners();
      return false;
    }

    try {
      _state = ViewState.loading;
      notifyListeners();

      // Set table status to Occupied
      TableRepository.instance.setStatus(target.id, TableStatus.occupied);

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

  Future<bool> joinQueueInstead({
    required String name,
    required String phone,
  }) async {
    try {
      _state = ViewState.loading;
      notifyListeners();

      final newEntry = QueueEntry(
        id: 'QE-${DateTime.now().millisecondsSinceEpoch}',
        customerName: name.trim().isEmpty ? 'Walk-in Guest' : name.trim(),
        phone: phone.trim().isEmpty ? '9800000000' : phone.trim(),
        partySize: _partySize,
        joinedAt: DateTime.now(),
        status: QueueStatus.waiting,
        source: QueueSource.walkIn,
      );

      await queueRepository.joinWalkIn(newEntry);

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
}
