/// Guest review model.
class Review {
  final String id;
  final String customerName;
  final int rating; // 1 to 5
  final String comment;
  final DateTime createdAt;
  final String bookingId;
  final String? partnerReply;
  final DateTime? repliedAt;
  final bool isReported;
  final String? reportReason;

  const Review({
    required this.id,
    required this.customerName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    required this.bookingId,
    this.partnerReply,
    this.repliedAt,
    this.isReported = false,
    this.reportReason,
  });

  Review copyWith({
    String? id,
    String? customerName,
    int? rating,
    String? comment,
    DateTime? createdAt,
    String? bookingId,
    String? partnerReply,
    DateTime? repliedAt,
    bool? isReported,
    String? reportReason,
  }) {
    return Review(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      bookingId: bookingId ?? this.bookingId,
      partnerReply: partnerReply ?? this.partnerReply,
      repliedAt: repliedAt ?? this.repliedAt,
      isReported: isReported ?? this.isReported,
      reportReason: reportReason ?? this.reportReason,
    );
  }
}

/// Aggregate rating summary model.
class RatingSummary {
  final double average;
  final int totalCount;
  final Map<int, int> starCounts; // 5: 50, 4: 20, 3: 10, 2: 3, 1: 1

  const RatingSummary({
    required this.average,
    required this.totalCount,
    required this.starCounts,
  });
}

/// Discount offer type enum.
enum PromotionType { fixedAmount, percentage }

/// Computed promotion status enum.
enum PromotionStatus { active, scheduled, expired, paused }

/// Promotion offer model.
class Promotion {
  final String id;
  final String title;
  final String description;
  final PromotionType type;
  final double value; // e.g. 20 (for 20%) or 200 (for Rs. 200)
  final DateTime startDate;
  final DateTime endDate;
  final int? minSpend;
  final int? minGuests;
  final List<String> applicableDays;
  final String? timeWindow; // e.g. "4:00 PM - 7:00 PM"
  final int? usageLimit;
  final int usedCount;
  final bool isActive;

  const Promotion({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.value,
    required this.startDate,
    required this.endDate,
    this.minSpend,
    this.minGuests,
    this.applicableDays = const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    this.timeWindow,
    this.usageLimit,
    this.usedCount = 0,
    this.isActive = true,
  });

  PromotionStatus get status {
    if (!isActive) return PromotionStatus.paused;
    final now = DateTime.now();
    if (now.isBefore(startDate)) return PromotionStatus.scheduled;
    if (now.isAfter(endDate)) return PromotionStatus.expired;
    return PromotionStatus.active;
  }

  String get discountLabel {
    if (type == PromotionType.percentage) {
      return '${value.toInt()}% OFF';
    } else {
      return 'Rs. ${value.toInt()} OFF';
    }
  }

  Promotion copyWith({
    String? id,
    String? title,
    String? description,
    PromotionType? type,
    double? value,
    DateTime? startDate,
    DateTime? endDate,
    int? minSpend,
    int? minGuests,
    List<String>? applicableDays,
    String? timeWindow,
    int? usageLimit,
    int? usedCount,
    bool? isActive,
  }) {
    return Promotion(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      value: value ?? this.value,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      minSpend: minSpend ?? this.minSpend,
      minGuests: minGuests ?? this.minGuests,
      applicableDays: applicableDays ?? this.applicableDays,
      timeWindow: timeWindow ?? this.timeWindow,
      usageLimit: usageLimit ?? this.usageLimit,
      usedCount: usedCount ?? this.usedCount,
      isActive: isActive ?? this.isActive,
    );
  }
}
