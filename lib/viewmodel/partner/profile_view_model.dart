// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../model/partner/menu_item.dart';
import '../../model/partner/restaurant_table.dart';
import '../../Repository/partner/menu_repository.dart';
import '../../Repository/partner/table_repository.dart';

enum ViewState { idle, loading, success, error }

class ProfileViewModel extends ChangeNotifier {
  final TableRepository _tableRepository;
  final MenuRepository _menuRepository;

  StreamSubscription<List<RestaurantTable>>? _tablesSubscription;
  StreamSubscription<List<MenuItem>>? _menuSubscription;

  List<RestaurantTable> _tables = [];
  List<MenuItem> _menuItems = [];

  ViewState _state = ViewState.loading;
  String? _errorMessage;

  ProfileViewModel({
    required TableRepository tableRepository,
    required MenuRepository menuRepository,
  })  : _tableRepository = tableRepository,
        _menuRepository = menuRepository {
    _subscribe();
  }

  List<RestaurantTable> get tables => _tables;
  List<MenuItem> get menuItems => _menuItems;

  int get tableCount => _tables.length;
  int get totalSeats => _tables.fold(0, (sum, t) => sum + t.seats);
  int get menuItemCount => _menuItems.length;

  ViewState get state => _state;
  String? get errorMessage => _errorMessage;

  void _subscribe() {
    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();

    _tablesSubscription?.cancel();
    _tablesSubscription = _tableRepository.watchTables().listen(
      (list) {
        _tables = List<RestaurantTable>.from(list)
          ..sort((a, b) => a.number.compareTo(b.number));
        _state = ViewState.success;
        notifyListeners();
      },
      onError: (e) {
        _state = ViewState.error;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        notifyListeners();
      },
    );

    _menuSubscription?.cancel();
    _menuSubscription = _menuRepository.watchMenu().listen(
      (list) {
        _menuItems = List<MenuItem>.from(list)
          ..sort((a, b) =>
              a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        _state = ViewState.success;
        notifyListeners();
      },
      onError: (e) {
        _state = ViewState.error;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        notifyListeners();
      },
    );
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
      await _tableRepository.addTable(number, seats);
      return null;
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  Future<String?> addMenuItem(String nameStr, String priceStr) async {
    final nameTrimmed = nameStr.trim();
    final priceTrimmed = priceStr.trim();

    if (nameTrimmed.isEmpty) {
      return 'Item name is required';
    }

    if (priceTrimmed.isEmpty) {
      return 'Price is required';
    }
    final price = int.tryParse(priceTrimmed);
    if (price == null || price <= 0) {
      return 'Price must be greater than Rs. 0';
    }

    try {
      await _menuRepository.addItem(nameTrimmed, price);
      return null;
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  Future<void> retry() async {
    _subscribe();
  }

  @override
  void dispose() {
    _tablesSubscription?.cancel();
    _menuSubscription?.cancel();
    super.dispose();
  }
}
