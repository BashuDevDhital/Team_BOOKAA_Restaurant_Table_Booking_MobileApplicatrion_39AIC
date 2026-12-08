import '../../model/partner/review_models.dart';

abstract class PromotionRepository {
  Future<List<Promotion>> getPromotions();
  Future<void> addPromotion(Promotion promotion);
  Future<void> updatePromotion(Promotion promotion);
  Future<void> deletePromotion(String id);
  Future<void> toggleActive(String id, bool isActive);
}
