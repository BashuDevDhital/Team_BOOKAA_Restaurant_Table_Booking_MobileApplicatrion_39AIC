import 'package:flutter/material.dart';
import '../../model/partner/booking_models.dart';
import '../../Repository/partner/booking_repository.dart';
import '../../model/partner/table_models.dart';
import 'orders_view_model.dart';

class ActiveBlock {
  final String id;
  final List<String> tableIds;
  final List<String> tableNames;
  final DateTime start;
  final DateTime end;
  final String reason;

  ActiveBlock({
    required this.id,
    required this.tableIds,
    required this.tableNames,
    required this.start,
    required this.end,
    required this.reason,
  });
}

/// ViewModel for Blocking Tables & Temporary Closures.
class BlockTablesViewModel extends ChangeNotifier {
  final BookingRepository bookingRepository;

  ViewState _state = ViewState.idle;
  ViewState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  final Set<String> _selectedTableIds = {};
  Set<String> get selectedTableIds => Set.unmodifiable(_selectedTableIds);

  DateTime _startDate = DateTime.now();
  DateTime get startDate => _startDate;

  DateTime _endDate = DateTime.now().add(const Duration(hours: 4));
  DateTime get endDate => _endDate;

  bool _isBlockFromNow = true;
  bool get isBlockFromNow => _isBlockFromNow;

  String _reason = 'Maintenance';
  String get reason => _reason;

  final List<ActiveBlock> _activeBlocks = [];
  List<ActiveBlock> get activeBlocks => List.unmodifiable(_activeBlocks);

  final List<String> reasonsList = [
    'Maintenance',
    'Private Event',
    'Staff Training',
    'Other',
  ];

  BlockTablesViewModel({required this.bookingRepository});

  void toggleTableSelection(String tableId) {
    if (_selectedTableIds.contains(tableId)) {
      _selectedTableIds.remove(tableId);
    } else {
      _selectedTableIds.add(tableId);
    }
    notifyListeners();
  }

  void selectAllTablesInSection(String sectionId) {
    final secTables = TableRepository.instance.tables
        .where((t) => t.sectionId == sectionId)
        .map((t) => t.id);
    _selectedTableIds.addAll(secTables);
    notifyListeners();
  }

  void setDateRange(DateTime start, DateTime end) {
    _startDate = start;
    _endDate = end;
    notifyListeners();
  }

  void setBlockFromNow(bool fromNow) {
    _isBlockFromNow = fromNow;
    if (fromNow) {
      _startDate = DateTime.now();
      _endDate = DateTime.now().add(const Duration(hours: 4));
    }
    notifyListeners();
  }

  void setReason(String newReason) {
    _reason = newReason;
    notifyListeners();
  }

  /// Finds any customer booking that overlaps with selected tables & time range
  Future<List<Booking>> findConflictingBookings() async {
    final allBookings = await bookingRepository.getBookings();
    return allBookings.where((b) {
      if (!_selectedTableIds.contains(b.tableId)) {
        return false;
      }
      if (b.status == BookingStatus.cancelled ||
          b.status == BookingStatus.completed) {
        return false;
      }

      final bStart = b.fullArrivalDateTime;
      final bEnd = b.fullEndDateTime;

      return bStart.isBefore(_endDate) && bEnd.isAfter(_startDate);
    }).toList();
  }

  Future<bool> confirmBlock(String noteIfOther) async {
    if (_selectedTableIds.isEmpty) {
      _errorMessage = 'Please select at least one table to block.';
      _state = ViewState.error;
      notifyListeners();
      return false;
    }

    try {
      _state = ViewState.loading;
      notifyListeners();

      final selectedTables = TableRepository.instance.tables
          .where((t) => _selectedTableIds.contains(t.id))
          .toList();

      final tableNames = selectedTables.map((t) => t.name).toList();
      final finalReason =
          _reason == 'Other' ? 'Other: $noteIfOther' : _reason;

      // Mark tables as Unavailable
      for (var id in _selectedTableIds) {
        TableRepository.instance.setStatus(id, TableStatus.unavailable);
      }

      // Add to active blocks
      _activeBlocks.add(ActiveBlock(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        tableIds: List.from(_selectedTableIds),
        tableNames: tableNames,
        start: _startDate,
        end: _endDate,
        reason: finalReason,
      ));

      _selectedTableIds.clear();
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

  void removeActiveBlock(ActiveBlock block) {
    for (var id in block.tableIds) {
      TableRepository.instance.setStatus(id, TableStatus.available);
    }
    _activeBlocks.removeWhere((b) => b.id == block.id);
    notifyListeners();
  }
}
