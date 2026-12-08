import 'package:flutter/foundation.dart';
import '../../model/partner/review_models.dart';
import '../../Repository/partner/review_repository.dart';
import 'orders_view_model.dart';

class ReviewsViewModel extends ChangeNotifier {
  final ReviewRepository repository;

  ViewState _state = ViewState.loading;
  ViewState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<Review> _allReviews = [];
  RatingSummary? _summary;
  RatingSummary? get summary => _summary;

  // Filter: 'all', '5', '4', '3', '2', '1', 'needs_reply'
  String _selectedFilter = 'all';
  String get selectedFilter => _selectedFilter;

  ReviewsViewModel({required this.repository}) {
    loadReviews();
  }

  Future<void> loadReviews() async {
    try {
      _state = ViewState.loading;
      notifyListeners();

      _summary = await repository.getSummary();
      _allReviews = await repository.getReviews();

      _state = ViewState.success;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _state = ViewState.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  List<Review> get filteredReviews {
    return _allReviews.where((r) {
      if (_selectedFilter == 'needs_reply' && r.partnerReply != null) {
        return false;
      }
      if (_selectedFilter == '5' && r.rating != 5) return false;
      if (_selectedFilter == '4' && r.rating != 4) return false;
      if (_selectedFilter == '3' && r.rating != 3) return false;
      if (_selectedFilter == '2' && r.rating != 2) return false;
      if (_selectedFilter == '1' && r.rating != 1) return false;
      return true;
    }).toList();
  }

  Future<bool> replyToReview(String id, String text) async {
    try {
      await repository.replyToReview(id, text);
      await loadReviews();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> reportReview(String id, String reason) async {
    try {
      await repository.reportReview(id, reason);
      await loadReviews();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
