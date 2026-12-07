import 'dart:async';
import '../../model/partner/review_models.dart';
import '../review_repository.dart';

class MockReviewRepository implements ReviewRepository {
  final List<Review> _reviews = [];

  MockReviewRepository() {
    _seedReviews();
  }

  void _seedReviews() {
    final now = DateTime.now();

    _reviews.addAll([
      Review(
        id: 'REV-101',
        customerName: 'Aayush Shrestha',
        rating: 5,
        comment: 'Amazing rooftop view in Thamel! The Woodfired Margherita Pizza was super fresh and authentic.',
        createdAt: now.subtract(const Duration(days: 1)),
        bookingId: 'BK-1029',
        partnerReply: 'Thank you Aayush! We are delighted you loved the pizza and rooftop ambiance.',
        repliedAt: now.subtract(const Duration(hours: 12)),
      ),
      Review(
        id: 'REV-102',
        customerName: 'Sita Gurung',
        rating: 5,
        comment: 'Great hospitality. Staff provided a clean high chair for our baby immediately.',
        createdAt: now.subtract(const Duration(days: 2)),
        bookingId: 'BK-1025',
      ),
      Review(
        id: 'REV-103',
        customerName: 'Anish Thapa',
        rating: 4,
        comment: 'Steamed chicken momo with extra soup was excellent. Slightly busy around 7 PM.',
        createdAt: now.subtract(const Duration(days: 3)),
        bookingId: 'BK-1021',
        partnerReply: 'Thanks Anish! Peak hours get busy but we are speeding up kitchen prep.',
        repliedAt: now.subtract(const Duration(days: 2)),
      ),
      Review(
        id: 'REV-104',
        customerName: 'Pooja Sharma',
        rating: 5,
        comment: 'Loved the organic breakfast bowl and specialty cold brew coffee!',
        createdAt: now.subtract(const Duration(days: 4)),
        bookingId: 'BK-1031',
      ),
      Review(
        id: 'REV-105',
        customerName: 'Rohan Karki',
        rating: 3,
        comment: 'Food was decent but waited 20 mins for drinks to arrive.',
        createdAt: now.subtract(const Duration(days: 5)),
        bookingId: 'BK-1032',
      ),
      Review(
        id: 'REV-106',
        customerName: 'Kiran Adhikari',
        rating: 5,
        comment: 'Clean outdoor tables and pleasant breeze. Perfect spot for family dinner.',
        createdAt: now.subtract(const Duration(days: 6)),
        bookingId: 'BK-1018',
      ),
      Review(
        id: 'REV-107',
        customerName: 'Sweta Joshi',
        rating: 4,
        comment: 'Good music and polite servers. Will definitely visit again.',
        createdAt: now.subtract(const Duration(days: 7)),
        bookingId: 'BK-1015',
      ),
      Review(
        id: 'REV-108',
        customerName: 'Pradeep Maharjan',
        rating: 5,
        comment: 'Best Masala Chai in Thamel! Highly recommended.',
        createdAt: now.subtract(const Duration(days: 8)),
        bookingId: 'BK-1002',
      ),
      Review(
        id: 'REV-109',
        customerName: 'Salina Tamang',
        rating: 2,
        comment: 'Music was too loud for conversation during dinner.',
        createdAt: now.subtract(const Duration(days: 10)),
        bookingId: 'BK-0995',
      ),
      Review(
        id: 'REV-110',
        customerName: 'Mani Raj',
        rating: 5,
        comment: 'Seamless table reservation and instant deposit confirmation.',
        createdAt: now.subtract(const Duration(days: 12)),
        bookingId: 'BK-0988',
      ),
    ]);
  }

  @override
  Future<List<Review>> getReviews() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_reviews);
  }

  @override
  Future<RatingSummary> getSummary() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return const RatingSummary(
      average: 4.7,
      totalCount: 10,
      starCounts: {1: 0, 2: 1, 3: 1, 4: 2, 5: 6},
    );
  }

  @override
  Future<void> replyToReview(String id, String text) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final idx = _reviews.indexWhere((r) => r.id == id);
    if (idx != -1) {
      _reviews[idx] = _reviews[idx].copyWith(
        partnerReply: text,
        repliedAt: DateTime.now(),
      );
    }
  }

  @override
  Future<void> reportReview(String id, String reason) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final idx = _reviews.indexWhere((r) => r.id == id);
    if (idx != -1) {
      _reviews[idx] = _reviews[idx].copyWith(
        isReported: true,
        reportReason: reason,
      );
    }
  }

  // TODO: Replace mock review repository with ApiReviewRepository for Flask REST API.
}
