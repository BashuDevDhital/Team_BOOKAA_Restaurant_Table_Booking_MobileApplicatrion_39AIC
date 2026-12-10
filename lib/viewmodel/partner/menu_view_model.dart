import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../model/partner/menu_models.dart';
import '../../Repository/partner/menu_repository.dart';
import 'orders_view_model.dart';

class MenuViewModel extends ChangeNotifier {
  final MenuRepository repository;

  StreamSubscription<List<MenuCategory>>? _catSub;
  StreamSubscription<List<MenuItem>>? _itemSub;

  ViewState _state = ViewState.loading;
  ViewState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<MenuCategory> _categories = [];
  List<MenuCategory> get categories => List.unmodifiable(_categories);

  List<MenuItem> _allItems = [];

  String _selectedCategoryId = 'all';
  String get selectedCategoryId => _selectedCategoryId;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  MenuViewModel({required this.repository}) {
    _initSubscriptions();
  }

  void _initSubscriptions() {
    _state = ViewState.loading;
    notifyListeners();

    _catSub = repository.watchCategories().listen((cats) {
      _categories = List.from(cats)..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      notifyListeners();
    });

    _itemSub = repository.watchItems().listen(
      (items) {
        _allItems = items;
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

  void setSelectedCategory(String catId) {
    _selectedCategoryId = catId;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  int countForCategory(String catId) {
    if (catId == 'all') return _allItems.length;
    return _allItems.where((i) => i.categoryId == catId).length;
  }

  List<MenuItem> get filteredItems {
    return _allItems.where((item) {
      if (_selectedCategoryId != 'all' && item.categoryId != _selectedCategoryId) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        final matchName = item.name.toLowerCase().contains(q);
        final matchDesc = item.description.toLowerCase().contains(q);
        if (!matchName && !matchDesc) return false;
      }
      return true;
    }).toList();
  }

  Future<void> setAvailability(String itemId, ItemAvailability availability) async {
    await repository.setAvailability(itemId, availability);
  }

  Future<void> addCategory(String name) async {
    await repository.addCategory(name);
  }

  Future<void> updateCategory(String id, String name, bool isVisible) async {
    await repository.updateCategory(id, name, isVisible);
  }

  Future<void> deleteCategory(String id) async {
    await repository.deleteCategory(id);
  }

  @override
  void dispose() {
    _catSub?.cancel();
    _itemSub?.cancel();
    super.dispose();
  }
}
