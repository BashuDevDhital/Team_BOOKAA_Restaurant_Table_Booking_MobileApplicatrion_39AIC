import 'package:flutter/material.dart';

/// Operational status of a table booking.
enum BookingStatus {
  awaitingPayment,
  confirmed,
  arrived,
  completed,
  cancelled,
  noShow,
}

extension BookingStatusExtension on BookingStatus {
  String get label {
    switch (this) {
      case BookingStatus.awaitingPayment:
        return 'Awaiting Payment';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.arrived:
        return 'Arrived / Seated';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
      case BookingStatus.noShow:
        return 'No-Show';
    }
  }

  Color get color {
    switch (this) {
      case BookingStatus.awaitingPayment:
        return const Color(0xFFB54708); // Amber
      case BookingStatus.confirmed:
        return const Color(0xFFFF6B0F); // Orange
      case BookingStatus.arrived:
        return const Color(0xFF2E9B5A); // Green
      case BookingStatus.completed:
        return const Color(0xFF7A756C); // Gray
      case BookingStatus.cancelled:
        return const Color(0xFFD92D20); // Red
      case BookingStatus.noShow:
        return const Color(0xFF9B1C1C); // Dark Red
    }
  }

  Color get tint {
    switch (this) {
      case BookingStatus.awaitingPayment:
        return const Color(0xFFFEF0C7);
      case BookingStatus.confirmed:
        return const Color(0xFFFFE3D6);
      case BookingStatus.arrived:
        return const Color(0xFFE4EFE4);
      case BookingStatus.completed:
        return const Color(0xFFEDEDF0);
      case BookingStatus.cancelled:
        return const Color(0xFFFEE4E2);
      case BookingStatus.noShow:
        return const Color(0xFFFDE8E8);
    }
  }
}

/// Deposit & reservation payment status.
enum PaymentStatus {
  notRequired,
  pending,
  successful,
  failed,
  refunded,
}

extension PaymentStatusExtension on PaymentStatus {
  String get label {
    switch (this) {
      case PaymentStatus.notRequired:
        return 'No Deposit Required';
      case PaymentStatus.pending:
        return 'Awaiting Payment';
      case PaymentStatus.successful:
        return 'Deposit Paid';
      case PaymentStatus.failed:
        return 'Payment Failed';
      case PaymentStatus.refunded:
        return 'Refunded';
    }
  }

  Color get color {
    switch (this) {
      case PaymentStatus.notRequired:
        return const Color(0xFF7A756C);
      case PaymentStatus.pending:
        return const Color(0xFFB54708);
      case PaymentStatus.successful:
        return const Color(0xFF2E9B5A);
      case PaymentStatus.failed:
        return const Color(0xFFD92D20);
      case PaymentStatus.refunded:
        return const Color(0xFF0F8B8D);
    }
  }
}

/// Event timeline entry for booking lifecycle.
class BookingEvent {
  final DateTime time;
  final String text;
  final String actor; // e.g. "Customer", "Receptionist", "System"

  const BookingEvent({
    required this.time,
    required this.text,
    required this.actor,
  });

  Map<String, dynamic> toJson() => {
        'time': time.toIso8601String(),
        'text': text,
        'actor': actor,
      };

  factory BookingEvent.fromJson(Map<String, dynamic> json) => BookingEvent(
        time: DateTime.parse(json['time'] as String),
        text: json['text'] as String,
        actor: json['actor'] as String,
      );
}

/// Restaurant policy model for deposits, cancellation deadlines, and grace periods.
class RestaurantPolicy {
  final int depositAmount; // e.g. 1000
  final int cancellationDeadlineHours; // e.g. 2
  final int graceMinutes; // e.g. 15

  const RestaurantPolicy({
    this.depositAmount = 1000,
    this.cancellationDeadlineHours = 2,
    this.graceMinutes = 15,
  });
}

/// Primary Booking domain model.
class Booking {
  final String id; // e.g. "BK-1042"
  final String customerName;
  final String phone;
  final String email;
  final int guests;
  final String tableId;
  final String tableName;
  final String sectionName;
  final DateTime date;
  final String arrivalTimeStr; // e.g. "7:30 PM"
  final int arrivalHour; // 17..23
  final int arrivalMinute; // 0..59
  final int durationMinutes; // default 90
  final BookingStatus status;
  final PaymentStatus paymentStatus;
  final int depositAmount;
  final String? paymentReference;
  final String? specialRequests;
  final bool hasPreOrder;
  final String? preOrderSummary; // e.g. "3 items - Rs. 1,450 - Paid"
  final DateTime createdAt;
  final DateTime? holdExpiresAt;
  final String? cancelReason;
  final List<BookingEvent> history;

  const Booking({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.email,
    required this.guests,
    required this.tableId,
    required this.tableName,
    required this.sectionName,
    required this.date,
    required this.arrivalTimeStr,
    required this.arrivalHour,
    required this.arrivalMinute,
    this.durationMinutes = 90,
    required this.status,
    required this.paymentStatus,
    this.depositAmount = 1000,
    this.paymentReference,
    this.specialRequests,
    this.hasPreOrder = false,
    this.preOrderSummary,
    required this.createdAt,
    this.holdExpiresAt,
    this.cancelReason,
    this.history = const [],
  });

  DateTime get fullArrivalDateTime => DateTime(
        date.year,
        date.month,
        date.day,
        arrivalHour,
        arrivalMinute,
      );

  DateTime get fullEndDateTime =>
      fullArrivalDateTime.add(Duration(minutes: durationMinutes));

  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  bool get isUpcoming {
    final now = DateTime.now();
    return fullArrivalDateTime.isAfter(now) &&
        (status == BookingStatus.confirmed ||
            status == BookingStatus.awaitingPayment);
  }

  bool canCheckIn() {
    return status == BookingStatus.confirmed;
  }

  bool canMarkNoShow({int graceMinutes = 15}) {
    if (status != BookingStatus.confirmed) return false;
    final graceTime = fullArrivalDateTime.add(Duration(minutes: graceMinutes));
    return DateTime.now().isAfter(graceTime);
  }

  String noShowAvailableTimeStr({int graceMinutes = 15}) {
    final graceTime = fullArrivalDateTime.add(Duration(minutes: graceMinutes));
    final hourStr = graceTime.hour % 12 == 0 ? 12 : graceTime.hour % 12;
    final minStr = graceTime.minute.toString().padLeft(2, '0');
    final amPm = graceTime.hour >= 12 ? 'PM' : 'AM';
    return '$hourStr:$minStr $amPm';
  }

  Booking copyWith({
    String? id,
    String? customerName,
    String? phone,
    String? email,
    int? guests,
    String? tableId,
    String? tableName,
    String? sectionName,
    DateTime? date,
    String? arrivalTimeStr,
    int? arrivalHour,
    int? arrivalMinute,
    int? durationMinutes,
    BookingStatus? status,
    PaymentStatus? paymentStatus,
    int? depositAmount,
    String? paymentReference,
    String? specialRequests,
    bool? hasPreOrder,
    String? preOrderSummary,
    DateTime? createdAt,
    DateTime? holdExpiresAt,
    String? cancelReason,
    List<BookingEvent>? history,
  }) {
    return Booking(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      guests: guests ?? this.guests,
      tableId: tableId ?? this.tableId,
      tableName: tableName ?? this.tableName,
      sectionName: sectionName ?? this.sectionName,
      date: date ?? this.date,
      arrivalTimeStr: arrivalTimeStr ?? this.arrivalTimeStr,
      arrivalHour: arrivalHour ?? this.arrivalHour,
      arrivalMinute: arrivalMinute ?? this.arrivalMinute,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      depositAmount: depositAmount ?? this.depositAmount,
      paymentReference: paymentReference ?? this.paymentReference,
      specialRequests: specialRequests ?? this.specialRequests,
      hasPreOrder: hasPreOrder ?? this.hasPreOrder,
      preOrderSummary: preOrderSummary ?? this.preOrderSummary,
      createdAt: createdAt ?? this.createdAt,
      holdExpiresAt: holdExpiresAt ?? this.holdExpiresAt,
      cancelReason: cancelReason ?? this.cancelReason,
      history: history ?? this.history,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'customerName': customerName,
        'phone': phone,
        'email': email,
        'guests': guests,
        'tableId': tableId,
        'tableName': tableName,
        'sectionName': sectionName,
        'date': date.toIso8601String(),
        'arrivalTimeStr': arrivalTimeStr,
        'arrivalHour': arrivalHour,
        'arrivalMinute': arrivalMinute,
        'durationMinutes': durationMinutes,
        'status': status.index,
        'paymentStatus': paymentStatus.index,
        'depositAmount': depositAmount,
        'paymentReference': paymentReference,
        'specialRequests': specialRequests,
        'hasPreOrder': hasPreOrder,
        'preOrderSummary': preOrderSummary,
        'createdAt': createdAt.toIso8601String(),
        'holdExpiresAt': holdExpiresAt?.toIso8601String(),
        'cancelReason': cancelReason,
        'history': history.map((e) => e.toJson()).toList(),
      };

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
        id: json['id'] as String,
        customerName: json['customerName'] as String,
        phone: json['phone'] as String,
        email: json['email'] as String,
        guests: json['guests'] as int,
        tableId: json['tableId'] as String,
        tableName: json['tableName'] as String,
        sectionName: json['sectionName'] as String,
        date: DateTime.parse(json['date'] as String),
        arrivalTimeStr: json['arrivalTimeStr'] as String,
        arrivalHour: json['arrivalHour'] as int,
        arrivalMinute: json['arrivalMinute'] as int,
        durationMinutes: json['durationMinutes'] as int? ?? 90,
        status: BookingStatus.values[json['status'] as int],
        paymentStatus: PaymentStatus.values[json['paymentStatus'] as int],
        depositAmount: json['depositAmount'] as int? ?? 1000,
        paymentReference: json['paymentReference'] as String?,
        specialRequests: json['specialRequests'] as String?,
        hasPreOrder: json['hasPreOrder'] as bool? ?? false,
        preOrderSummary: json['preOrderSummary'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        holdExpiresAt: json['holdExpiresAt'] != null
            ? DateTime.parse(json['holdExpiresAt'] as String)
            : null,
        cancelReason: json['cancelReason'] as String?,
        history: (json['history'] as List? ?? [])
            .map((e) => BookingEvent.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// Filter options for bookings query.
class BookingFilter {
  final String? query;
  final DateTimeRange? dateRange;
  final List<BookingStatus>? statuses;
  final String? tableId;

  const BookingFilter({
    this.query,
    this.dateRange,
    this.statuses,
    this.tableId,
  });

  bool get isActive =>
      (query != null && query!.trim().isNotEmpty) ||
      dateRange != null ||
      (statuses != null && statuses!.isNotEmpty) ||
      (tableId != null && tableId!.trim().isNotEmpty);

  BookingFilter copyWith({
    String? query,
    DateTimeRange? dateRange,
    List<BookingStatus>? statuses,
    String? tableId,
  }) {
    return BookingFilter(
      query: query ?? this.query,
      dateRange: dateRange ?? this.dateRange,
      statuses: statuses ?? this.statuses,
      tableId: tableId ?? this.tableId,
    );
  }
}
