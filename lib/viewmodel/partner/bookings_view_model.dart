import 'dart:async';
import 'package:flutter/material.dart';
import '../../model/partner/booking_models.dart';
import '../../Repository/partner/booking_repository.dart';
import 'orders_view_model.dart';

/// ViewModel managing Bookings list, calendar modes, filtering, search, and live updates.
class BookingsViewModel extends ChangeNotifier {
  final BookingRepository repository;

  StreamSubscription<List<Booking>>? _subscription;
  Timer? _debounceTimer;

  ViewState _state = ViewState.loading;
  ViewState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<Booking> _allBookings = [];

  // View Mode: 0 = List View, 1 = Calendar View
  int _viewMode = 0;
  int get viewMode => _viewMode;

  // Calendar Mode: 0 = Day, 1 = Week, 2 = Month
  int _calendarMode = 0;
  int get calendarMode => _calendarMode;

  DateTime _selectedCalendarDate = DateTime.now();
  DateTime get selectedCalendarDate => _selectedCalendarDate;

  // List Tab Selection: 0 = Today, 1 = Upcoming, 2 = Completed, 3 = Cancelled, 4 = No-show
  int _selectedListTab = 0;
  int get selectedListTab => _selectedListTab;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  BookingFilter _filter = const BookingFilter();
  BookingFilter get filter => _filter;

  BookingsViewModel({required this.repository}) {
    _subscribeToBookings();
  }

  void _subscribeToBookings() {
    _state = ViewState.loading;
    notifyListeners();

    _subscription = repository.watchBookings().listen(
      (bookings) {
        _allBookings = bookings;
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

  void setViewMode(int mode) {
    _viewMode = mode;
    notifyListeners();
  }

  void setCalendarMode(int mode) {
    _calendarMode = mode;
    notifyListeners();
  }

  void setSelectedCalendarDate(DateTime date) {
    _selectedCalendarDate = date;
    notifyListeners();
  }

  void navigateCalendarDate(int days) {
    if (_calendarMode == 2) {
      // Month navigation
      _selectedCalendarDate = DateTime(
        _selectedCalendarDate.year,
        _selectedCalendarDate.month + days,
        _selectedCalendarDate.day,
      );
    } else if (_calendarMode == 1) {
      // Week navigation
      _selectedCalendarDate =
          _selectedCalendarDate.add(Duration(days: days * 7));
    } else {
      // Day navigation
      _selectedCalendarDate =
          _selectedCalendarDate.add(Duration(days: days));
    }
    notifyListeners();
  }

  void jumpToTodayCalendar() {
    _selectedCalendarDate = DateTime.now();
    notifyListeners();
  }

  void setSelectedListTab(int index) {
    _selectedListTab = index;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _searchQuery = query;
      notifyListeners();
    });
  }

  void applyFilter(BookingFilter newFilter) {
    _filter = newFilter;
    notifyListeners();
  }

  void clearFilter() {
    _filter = const BookingFilter();
    _searchQuery = '';
    notifyListeners();
  }

  // Summary Counts for List Tabs
  int get todayCount => _allBookings.where((b) => b.isToday).length;

  int get upcomingCount => _allBookings.where((b) => b.isUpcoming).length;

  int get completedCount => _allBookings
      .where((b) =>
          b.status == BookingStatus.completed ||
          b.status == BookingStatus.arrived)
      .length;

  int get cancelledCount =>
      _allBookings.where((b) => b.status == BookingStatus.cancelled).length;

  int get noShowCount =>
      _allBookings.where((b) => b.status == BookingStatus.noShow).length;

  // Active Filtered Bookings for List View
  List<Booking> get filteredListBookings {
    return _allBookings.where((b) {
      // List Tab Match
      if (_selectedListTab == 0 && !b.isToday) {
        return false;
      }
      if (_selectedListTab == 1 && !b.isUpcoming) {
        return false;
      }
      if (_selectedListTab == 2 &&
          (b.status != BookingStatus.completed &&
              b.status != BookingStatus.arrived)) {
        return false;
      }
      if (_selectedListTab == 3 && b.status != BookingStatus.cancelled) {
        return false;
      }
      if (_selectedListTab == 4 && b.status != BookingStatus.noShow) {
        return false;
      }

      // Search Query
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        final matchId = b.id.toLowerCase().contains(q);
        final matchName = b.customerName.toLowerCase().contains(q);
        final matchTable = b.tableName.toLowerCase().contains(q);
        if (!matchId && !matchName && !matchTable) return false;
      }

      // Filter Sheet Table ID
      if (_filter.tableId != null && _filter.tableId!.trim().isNotEmpty) {
        if (b.tableId != _filter.tableId) return false;
      }

      // Filter Sheet Statuses
      if (_filter.statuses != null && _filter.statuses!.isNotEmpty) {
        if (!_filter.statuses!.contains(b.status)) return false;
      }

      // Filter Sheet Date Range
      if (_filter.dateRange != null) {
        final start = DateTime(
          _filter.dateRange!.start.year,
          _filter.dateRange!.start.month,
          _filter.dateRange!.start.day,
        );
        final end = DateTime(
          _filter.dateRange!.end.year,
          _filter.dateRange!.end.month,
          _filter.dateRange!.end.day,
          23,
          59,
        );
        if (b.date.isBefore(start) || b.date.isAfter(end)) return false;
      }

      return true;
    }).toList()
      ..sort((a, b) => a.fullArrivalDateTime.compareTo(b.fullArrivalDateTime));
  }

  // Calendar Bookings for Selected Date
  List<Booking> bookingsForDate(DateTime date) {
    return _allBookings.where((b) {
      return b.date.year == date.year &&
          b.date.month == date.month &&
          b.date.day == date.day;
    }).toList()
      ..sort((a, b) => a.fullArrivalDateTime.compareTo(b.fullArrivalDateTime));
  }

  Future<void> refresh() async {
    try {
      _state = ViewState.loading;
      notifyListeners();
      final fresh = await repository.getBookings();
      _allOrdersRef(fresh);
    } catch (e) {
      _state = ViewState.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void _allOrdersRef(List<Booking> fresh) {
    _allBookings = fresh;
    _state = ViewState.success;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _debounceTimer?.cancel();
    super.dispose();
  }
}
