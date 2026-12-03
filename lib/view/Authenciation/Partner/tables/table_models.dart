import 'package:flutter/material.dart';
import '../../Widgets/app_theme.dart';

/// Table operational status enum.
enum TableStatus {
  available,
  reserved,
  booked,
  occupied,
  cleaning,
  unavailable,
}

extension TableStatusExtension on TableStatus {
  String get label {
    switch (this) {
      case TableStatus.available:
        return 'Available';
      case TableStatus.reserved:
        return 'Reserved';
      case TableStatus.booked:
        return 'Booked';
      case TableStatus.occupied:
        return 'Occupied';
      case TableStatus.cleaning:
        return 'Cleaning';
      case TableStatus.unavailable:
        return 'Unavailable';
    }
  }

  Color get color {
    switch (this) {
      case TableStatus.available:
        return AppColors.availabilityGreen;
      case TableStatus.reserved:
        return AppColors.amberText;
      case TableStatus.booked:
        return AppColors.primaryOrange;
      case TableStatus.occupied:
        return AppColors.textCharcoal;
      case TableStatus.cleaning:
        return const Color(0xFF2F6FDB);
      case TableStatus.unavailable:
        return const Color(0xFF9A948A);
    }
  }

  Color get tint {
    switch (this) {
      case TableStatus.available:
        return const Color(0xFFE4EFE4);
      case TableStatus.reserved:
        return AppColors.amberBg;
      case TableStatus.booked:
        return const Color(0xFFFFE3D6);
      case TableStatus.occupied:
        return const Color(0xFFEDEDF0);
      case TableStatus.cleaning:
        return const Color(0xFFE3EDFF);
      case TableStatus.unavailable:
        return const Color(0xFFECE6DA);
    }
  }
}

/// Physical geometry shape for canvas rendering.
enum TableShape { round, square, rectangle }

/// Section area within the restaurant (e.g. Indoor, Outdoor, Rooftop).
class FloorSection {
  final String id;
  String name;

  FloorSection({
    required this.id,
    required this.name,
  });
}

/// Single restaurant table model.
class RestaurantTable {
  final String id;
  String name;
  int capacity;
  String type; // Standard, Booth, Bar, High-top, Sofa
  String sectionId;
  TableShape shape;
  double x;
  double y;
  TableStatus status;
  bool bookableOnline;
  String? notes;

  RestaurantTable({
    required this.id,
    required this.name,
    required this.capacity,
    required this.type,
    required this.sectionId,
    required this.shape,
    required this.x,
    required this.y,
    this.status = TableStatus.available,
    this.bookableOnline = true,
    this.notes,
  });

  RestaurantTable copyWith({
    String? name,
    int? capacity,
    String? type,
    String? sectionId,
    TableShape? shape,
    double? x,
    double? y,
    TableStatus? status,
    bool? bookableOnline,
    String? notes,
  }) {
    return RestaurantTable(
      id: id,
      name: name ?? this.name,
      capacity: capacity ?? this.capacity,
      type: type ?? this.type,
      sectionId: sectionId ?? this.sectionId,
      shape: shape ?? this.shape,
      x: x ?? this.x,
      y: y ?? this.y,
      status: status ?? this.status,
      bookableOnline: bookableOnline ?? this.bookableOnline,
      notes: notes ?? this.notes,
    );
  }
}

/// Mock booking for conflict checks.
class MockTableBooking {
  final String id;
  final String tableId;
  final String guestName;
  final String time; // e.g. "7:30 PM"
  final DateTime bookingTime;

  MockTableBooking({
    required this.id,
    required this.tableId,
    this.guestName = 'Aayush',
    required this.time,
    required this.bookingTime,
  });
}

/// Central reactive repository for table & section state.
class TableRepository extends ChangeNotifier {
  TableRepository._() {
    _initMockData();
  }
  static final TableRepository instance = TableRepository._();

  final List<FloorSection> _sections = [];
  final List<RestaurantTable> _tables = [];
  final List<MockTableBooking> _mockBookings = [];

  List<FloorSection> get sections => List.unmodifiable(_sections);
  List<RestaurantTable> get tables => List.unmodifiable(_tables);
  List<MockTableBooking> get mockBookings => List.unmodifiable(_mockBookings);

  int get totalCount => _tables.length;

  int countByStatus(TableStatus status) =>
      _tables.where((t) => t.status == status).length;

  int get availableCount => countByStatus(TableStatus.available);
  int get reservedCount => countByStatus(TableStatus.reserved);
  int get bookedCount => countByStatus(TableStatus.booked);
  int get occupiedCount => countByStatus(TableStatus.occupied);
  int get cleaningCount => countByStatus(TableStatus.cleaning);

  void _initMockData() {
    _sections.addAll([
      FloorSection(id: 'sec_1', name: 'Indoor'),
      FloorSection(id: 'sec_2', name: 'Outdoor'),
      FloorSection(id: 'sec_3', name: 'Rooftop'),
    ]);

    _tables.addAll([
      // Indoor Section (6 tables)
      RestaurantTable(
        id: 'tbl_1',
        name: 'Table 1',
        capacity: 2,
        type: 'Standard',
        sectionId: 'sec_1',
        shape: TableShape.round,
        x: 40,
        y: 40,
        status: TableStatus.available,
      ),
      RestaurantTable(
        id: 'tbl_2',
        name: 'Table 2',
        capacity: 4,
        type: 'Booth',
        sectionId: 'sec_1',
        shape: TableShape.square,
        x: 180,
        y: 40,
        status: TableStatus.available,
      ),
      RestaurantTable(
        id: 'tbl_3',
        name: 'Table 3',
        capacity: 6,
        type: 'Booth',
        sectionId: 'sec_1',
        shape: TableShape.rectangle,
        x: 40,
        y: 180,
        status: TableStatus.reserved,
      ),
      RestaurantTable(
        id: 'tbl_4',
        name: 'Table 4',
        capacity: 4,
        type: 'Standard',
        sectionId: 'sec_1',
        shape: TableShape.square,
        x: 200,
        y: 180,
        status: TableStatus.booked,
      ),
      RestaurantTable(
        id: 'tbl_5',
        name: 'Table 5',
        capacity: 2,
        type: 'Bar',
        sectionId: 'sec_1',
        shape: TableShape.round,
        x: 40,
        y: 340,
        status: TableStatus.occupied,
      ),
      RestaurantTable(
        id: 'tbl_6',
        name: 'Table 6',
        capacity: 8,
        type: 'Sofa',
        sectionId: 'sec_1',
        shape: TableShape.rectangle,
        x: 180,
        y: 340,
        status: TableStatus.occupied,
      ),

      // Outdoor Section (4 tables)
      RestaurantTable(
        id: 'tbl_7',
        name: 'Table 7',
        capacity: 4,
        type: 'High-top',
        sectionId: 'sec_2',
        shape: TableShape.square,
        x: 40,
        y: 60,
        status: TableStatus.available,
      ),
      RestaurantTable(
        id: 'tbl_8',
        name: 'Table 8',
        capacity: 4,
        type: 'Standard',
        sectionId: 'sec_2',
        shape: TableShape.round,
        x: 180,
        y: 60,
        status: TableStatus.reserved,
      ),
      RestaurantTable(
        id: 'tbl_9',
        name: 'Table 9',
        capacity: 6,
        type: 'Standard',
        sectionId: 'sec_2',
        shape: TableShape.rectangle,
        x: 40,
        y: 220,
        status: TableStatus.booked,
      ),
      RestaurantTable(
        id: 'tbl_10',
        name: 'Table 10',
        capacity: 2,
        type: 'Standard',
        sectionId: 'sec_2',
        shape: TableShape.round,
        x: 200,
        y: 220,
        status: TableStatus.cleaning,
      ),

      // Rooftop Section (2 tables)
      RestaurantTable(
        id: 'tbl_11',
        name: 'Table 11',
        capacity: 4,
        type: 'Standard',
        sectionId: 'sec_3',
        shape: TableShape.square,
        x: 60,
        y: 80,
        status: TableStatus.available,
      ),
      RestaurantTable(
        id: 'tbl_12',
        name: 'Table 12',
        capacity: 6,
        type: 'Sofa',
        sectionId: 'sec_3',
        shape: TableShape.rectangle,
        x: 60,
        y: 240,
        status: TableStatus.reserved,
      ),
    ]);

    _mockBookings.addAll([
      MockTableBooking(
        id: 'mb_1',
        tableId: 'tbl_4',
        time: '7:30 PM',
        bookingTime: DateTime.now().add(const Duration(minutes: 45)),
      ),
      MockTableBooking(
        id: 'mb_2',
        tableId: 'tbl_9',
        time: '8:00 PM',
        bookingTime: DateTime.now().add(const Duration(minutes: 75)),
      ),
    ]);
  }

  void addSection(String name) {
    final id = 'sec_${DateTime.now().millisecondsSinceEpoch}';
    _sections.add(FloorSection(id: id, name: name));
    notifyListeners();
  }

  void renameSection(String id, String newName) {
    final idx = _sections.indexWhere((s) => s.id == id);
    if (idx != -1) {
      _sections[idx].name = newName;
      notifyListeners();
    }
  }

  bool deleteSection(String id) {
    final hasTables = _tables.any((t) => t.sectionId == id);
    if (hasTables) return false;
    _sections.removeWhere((s) => s.id == id);
    notifyListeners();
    return true;
  }

  void addTable(RestaurantTable table) {
    _tables.add(table);
    notifyListeners();
  }

  void updateTable(RestaurantTable table) {
    final idx = _tables.indexWhere((t) => t.id == table.id);
    if (idx != -1) {
      _tables[idx] = table;
      notifyListeners();
    }
  }

  void deleteTable(String id) {
    _tables.removeWhere((t) => t.id == id);
    _mockBookings.removeWhere((b) => b.tableId == id);
    notifyListeners();
  }

  void setStatus(String id, TableStatus status) {
    final idx = _tables.indexWhere((t) => t.id == id);
    if (idx != -1) {
      _tables[idx].status = status;
      notifyListeners();
    }
  }

  void savePositions(Map<String, Offset> newPositions) {
    for (var entry in newPositions.entries) {
      final idx = _tables.indexWhere((t) => t.id == entry.key);
      if (idx != -1) {
        _tables[idx].x = entry.value.dx;
        _tables[idx].y = entry.value.dy;
      }
    }
    notifyListeners();
  }

  MockTableBooking? getUpcomingBookingForTable(String tableId) {
    final now = DateTime.now();
    try {
      return _mockBookings.firstWhere(
        (b) =>
            b.tableId == tableId &&
            b.bookingTime.isAfter(now) &&
            b.bookingTime.isBefore(now.add(const Duration(hours: 2))),
      );
    } catch (_) {
      return null;
    }
  }

  // TODO: Replace in-memory table repository methods with Flask backend REST API calls.
}
