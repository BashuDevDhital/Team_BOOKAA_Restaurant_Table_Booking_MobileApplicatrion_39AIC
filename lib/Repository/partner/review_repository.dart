import '../../model/partner/review_models.dart';

abstract class ReviewRepository {
  Future<List<Review>> getReviews();
  Future<RatingSummary> getSummary();
  Future<void> replyToReview(String id, String text);
  Future<void> reportReview(String id, String reason);
}
