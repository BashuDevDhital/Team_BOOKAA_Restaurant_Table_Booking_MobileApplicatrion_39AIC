import 'package:flutter/foundation.dart';
import '../../model/partner/review_models.dart';
import '../../Repository/partner/promotion_repository.dart';
import 'orders_view_model.dart';

class PromotionsViewModel extends ChangeNotifier {
  final PromotionRepository repository;

  ViewState _state = ViewState.loading;
  ViewState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<Promotion> _allPromotions = [];

  // Tab: 0 = Active, 1 = Scheduled, 2 = Expired
  int _selectedTab = 0;
  int get selectedTab => _selectedTab;

  PromotionsViewModel({required this.repository}) {
    loadPromotions();
  }

  Future<void> loadPromotions() async {
    try {
      _state = ViewState.loading;
      notifyListeners();

      _allPromotions = await repository.getPromotions();

      _state = ViewState.success;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _state = ViewState.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void setSelectedTab(int index) {
    _selectedTab = index;
    notifyListeners();
  }

  List<Promotion> get filteredPromotions {
    return _allPromotions.where((p) {
      if (_selectedTab == 0 && p.status != PromotionStatus.active) return false;
      if (_selectedTab == 1 && p.status != PromotionStatus.scheduled) return false;
      if (_selectedTab == 2 && p.status != PromotionStatus.expired && p.status != PromotionStatus.paused) return false;
      return true;
    }).toList();
  }

  Future<bool> toggleActive(String id, bool isActive) async {
    try {
      await repository.toggleActive(id, isActive);
      await loadPromotions();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePromotion(String id) async {
    try {
      await repository.deletePromotion(id);
      await loadPromotions();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> savePromotion(Promotion promotion, bool isEdit) async {
    try {
      _state = ViewState.loading;
      notifyListeners();

      if (isEdit) {
        await repository.updatePromotion(promotion);
      } else {
        await repository.addPromotion(promotion);
      }

      await loadPromotions();
      return true;
    } catch (e) {
      _state = ViewState.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
