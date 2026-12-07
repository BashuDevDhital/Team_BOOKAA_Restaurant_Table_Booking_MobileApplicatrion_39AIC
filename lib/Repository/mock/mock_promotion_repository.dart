import 'dart:async';
import '../../model/partner/review_models.dart';
import '../promotion_repository.dart';

class MockPromotionRepository implements PromotionRepository {
  final List<Promotion> _promotions = [];

  MockPromotionRepository() {
    _seedPromotions();
  }

  void _seedPromotions() {
    final now = DateTime.now();

    _promotions.addAll([
      Promotion(
        id: 'PR-101',
        title: 'Happy Hour Special',
        description: '20% off all artisan pizzas and coffees between 4 PM and 7 PM.',
        type: PromotionType.percentage,
        value: 20,
        startDate: now.subtract(const Duration(days: 10)),
        endDate: now.add(const Duration(days: 30)),
        minSpend: 1000,
        timeWindow: '4:00 PM - 7:00 PM',
        usageLimit: 100,
        usedCount: 34,
        isActive: true,
      ),
      Promotion(
        id: 'PR-102',
        title: 'Flat Rs. 200 Discount',
        description: 'Flat Rs. 200 discount on table reservations with party size >= 4.',
        type: PromotionType.fixedAmount,
        value: 200,
        startDate: now.subtract(const Duration(days: 5)),
        endDate: now.add(const Duration(days: 15)),
        minGuests: 4,
        usageLimit: 50,
        usedCount: 18,
        isActive: true,
      ),
      Promotion(
        id: 'PR-103',
        title: 'New Year Rooftop Special',
        description: '15% discount on advance rooftop reservations for New Year Eve.',
        type: PromotionType.percentage,
        value: 15,
        startDate: now.add(const Duration(days: 10)),
        endDate: now.add(const Duration(days: 25)),
        minSpend: 2000,
        usageLimit: 30,
        usedCount: 0,
        isActive: true,
      ),
      Promotion(
        id: 'PR-104',
        title: 'Weekend Breakfast Bowl Offer',
        description: 'Rs. 100 off on all organic breakfast bowls every Saturday and Sunday.',
        type: PromotionType.fixedAmount,
        value: 100,
        startDate: now.subtract(const Duration(days: 20)),
        endDate: now.subtract(const Duration(days: 2)),
        applicableDays: ['Sat', 'Sun'],
        usageLimit: 40,
        usedCount: 40,
        isActive: false,
      ),
    ]);
  }

  @override
  Future<List<Promotion>> getPromotions() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_promotions);
  }

  @override
  Future<void> addPromotion(Promotion promotion) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _promotions.add(promotion);
  }

  @override
  Future<void> updatePromotion(Promotion promotion) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final idx = _promotions.indexWhere((p) => p.id == promotion.id);
    if (idx != -1) {
      _promotions[idx] = promotion;
    }
  }

  @override
  Future<void> deletePromotion(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _promotions.removeWhere((p) => p.id == id);
  }

  @override
  Future<void> toggleActive(String id, bool isActive) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final idx = _promotions.indexWhere((p) => p.id == id);
    if (idx != -1) {
      _promotions[idx] = _promotions[idx].copyWith(isActive: isActive);
    }
  }

  // TODO: Replace mock promotion repository with ApiPromotionRepository for Flask REST API.
}
