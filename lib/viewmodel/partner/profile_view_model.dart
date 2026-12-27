import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:boo_kaa/model/partner/menu_item.dart';
import 'package:boo_kaa/model/partner/restaurant_table.dart';
import 'package:boo_kaa/Repository/partner/menu_repository.dart';
import 'package:boo_kaa/Repository/partner/table_repository.dart';

class ProfileViewModel extends ChangeNotifier {
  final TableRepository _tableRepository;
  final MenuRepository _menuRepository;

  StreamSubscription<List<RestaurantTable>>? _tablesSubscription;
  StreamSubscription<List<MenuItem>>? _menuSubscription;

  List<RestaurantTable> _tables = [];
  List<MenuItem> _menuItems = [];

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

  void _subscribe() {
    setLoading(true);
    setError(null);

    _tablesSubscription?.cancel();
    _tablesSubscription = _tableRepository.watchTables().listen(
      (list) {
        _tables = List<RestaurantTable>.from(list)
          ..sort((a, b) => a.number.compareTo(b.number));
        setError(null);
        setLoading(false);
      },
      onError: (e) {
        setError(e.toString().replaceAll('Exception: ', ''));
        setLoading(false);
      },
    );

    _menuSubscription?.cancel();
    _menuSubscription = _menuRepository.watchMenu().listen(
      (list) {
        _menuItems = List<MenuItem>.from(list)
          ..sort((a, b) =>
              a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        setError(null);
        setLoading(false);
      },
      onError: (e) {
        setError(e.toString().replaceAll('Exception: ', ''));
        setLoading(false);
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

  Future<String?> addMenuItem(
    String nameStr,
    String priceStr, {
    String descriptionStr = '',
    String? photoPath,
    bool isChefSpecial = false,
  }) async {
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
      await _menuRepository.addItem(
        nameTrimmed,
        price,
        description: descriptionStr,
        photoPath: photoPath,
        isChefSpecial: isChefSpecial,
      );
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
