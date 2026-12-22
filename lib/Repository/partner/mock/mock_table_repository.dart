import 'dart:async';
import '../../../model/partner/queue_entry.dart';
import '../../../model/partner/restaurant_table.dart';
import '../../../model/partner/table_overview.dart';
import '../../../model/partner/table_reservation.dart';
import '../table_repository.dart';

class MockTableRepository implements TableRepository {
  final StreamController<List<TableOverview>> _controller =
      StreamController<List<TableOverview>>.broadcast();

  final List<RestaurantTable> _tables = [];
  final List<TableReservation> _reservations = [];
  final List<QueueEntry> _queue = [];

  MockTableRepository() {
    _initMockData();
  }

  void _initMockData() {
    final now = DateTime.now();

    _tables.addAll([
      const RestaurantTable(id: 't1', number: 1, seats: 2),
      const RestaurantTable(id: 't2', number: 2, seats: 2),
      const RestaurantTable(id: 't3', number: 3, seats: 4),
      const RestaurantTable(id: 't4', number: 4, seats: 4),
      const RestaurantTable(id: 't5', number: 5, seats: 4),
      const RestaurantTable(id: 't6', number: 6, seats: 6),
      const RestaurantTable(id: 't7', number: 7, seats: 6),
      const RestaurantTable(id: 't8', number: 8, seats: 8),
    ]);

    _reservations.addAll([
      TableReservation(
        id: 'res_1',
        tableId: 't3',
        customerName: 'Aayush Shrestha',
        guests: 4,
        time: now.add(const Duration(minutes: 30)),
        hasPreOrder: true,
      ),
      TableReservation(
        id: 'res_2',
        tableId: 't3',
        customerName: 'Rojina Karki',
        guests: 2,
        time: now.add(const Duration(hours: 3)),
        hasPreOrder: false,
      ),
      TableReservation(
        id: 'res_3',
        tableId: 't5',
        customerName: 'Sita Gurung',
        guests: 2,
        time: now.add(const Duration(minutes: 90)),
        hasPreOrder: false,
      ),
      TableReservation(
        id: 'res_4',
        tableId: 't6',
        customerName: 'Bishal Nepal',
        guests: 6,
        time: now.add(const Duration(minutes: 60)),
        hasPreOrder: true,
      ),
    ]);

    _queue.addAll([
      QueueEntry(
        id: 'q_1',
        tableId: 't3',
        customerName: 'Prakash Thapa',
        partySize: 3,
        joinedAt: now.subtract(const Duration(minutes: 12)),
      ),
      QueueEntry(
        id: 'q_2',
        tableId: 't3',
        customerName: 'Rojina Karki',
        partySize: 2,
        joinedAt: now.subtract(const Duration(minutes: 5)),
      ),
      QueueEntry(
        id: 'q_3',
        tableId: 't6',
        customerName: 'Anil Maharjan',
        partySize: 4,
        joinedAt: now.subtract(const Duration(minutes: 8)),
      ),
    ]);
  }

  List<TableOverview> _buildOverview() {
    return _tables.map((table) {
      final tableRes = _reservations
          .where((r) => r.tableId == table.id)
          .toList()
        ..sort((a, b) => a.time.compareTo(b.time));

      final tableQueue = _queue
          .where((q) => q.tableId == table.id)
          .toList()
        ..sort((a, b) => a.joinedAt.compareTo(b.joinedAt));

      return TableOverview(
        table: table,
        reservations: tableRes,
        queue: tableQueue,
      );
    }).toList();
  }

  void _notify() {
    if (!_controller.isClosed) {
      _controller.add(_buildOverview());
    }
  }

  @override
  Stream<List<TableOverview>> watchOverview() async* {
    yield _buildOverview();
    yield* _controller.stream;
  }

  @override
  Future<List<TableOverview>> getOverview() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _buildOverview();
  }

  @override
  Stream<List<RestaurantTable>> watchTables() async* {
    yield List<RestaurantTable>.from(_tables);
    yield* _controller.stream
        .map((overviews) => overviews.map((o) => o.table).toList());
  }

  @override
  Future<List<RestaurantTable>> getTables() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List<RestaurantTable>.from(_tables);
  }

  @override
  Future<RestaurantTable> addTable(int number, int seats) async {
    await Future.delayed(const Duration(milliseconds: 400));

    if (_tables.any((t) => t.number == number)) {
      throw Exception('Table number $number already exists.');
    }
    if (seats < 1 || seats > 20) {
      throw Exception('Seats must be between 1 and 20.');
    }

    final newTable = RestaurantTable(
      id: 't_${DateTime.now().millisecondsSinceEpoch}',
      number: number,
      seats: seats,
    );

    _tables.add(newTable);
    _tables.sort((a, b) => a.number.compareTo(b.number));
    _notify();

    return newTable;
  }

  @override
  Future<void> removeTable(String tableId) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final index = _tables.indexWhere((t) => t.id == tableId);
    if (index == -1) return;

    final table = _tables[index];
    final hasReservations = _reservations.any((r) => r.tableId == tableId);
    final hasQueue = _queue.any((q) => q.tableId == tableId);

    if (hasReservations || hasQueue) {
      throw Exception(
          'Table ${table.number} has reservations or a queue, so it cannot be removed.');
    }

    _tables.removeAt(index);
    _notify();
  }
}
