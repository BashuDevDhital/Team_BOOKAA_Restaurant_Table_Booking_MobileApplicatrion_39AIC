import 'package:flutter/material.dart';
import '../../app_theme.dart';

/// Formatting helper for price numbers: e.g. 12500 -> "Rs. 12,500"
String formatPrice(int price) {
  final buffer = StringBuffer();
  final str = price.toString();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(str[i]);
  }
  return 'Rs. $buffer';
}

/// Formatting helper for dates: e.g. DateTime(2026, 12, 4) -> "4 Dec 2026"
String formatDate(DateTime d) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}

/// Status of the restaurant partner's application.
enum ApplicationStatus {
  pending,
  approved,
  rejected,
  moreInfoRequired,
}

extension ApplicationStatusExtension on ApplicationStatus {
  String get label {
    switch (this) {
      case ApplicationStatus.pending:
        return 'Pending Review';
      case ApplicationStatus.approved:
        return 'Approved';
      case ApplicationStatus.rejected:
        return 'Application Rejected';
      case ApplicationStatus.moreInfoRequired:
        return 'Information Required';
    }
  }

  Color get color {
    switch (this) {
      case ApplicationStatus.pending:
        return AppColors.amberText;
      case ApplicationStatus.approved:
        return AppColors.availabilityGreen;
      case ApplicationStatus.rejected:
        return AppColors.errorRed;
      case ApplicationStatus.moreInfoRequired:
        return AppColors.amberText;
    }
  }

  Color get bgColor {
    switch (this) {
      case ApplicationStatus.pending:
        return AppColors.amberBg;
      case ApplicationStatus.approved:
        return const Color(0xFFE4EFE4);
      case ApplicationStatus.rejected:
        return const Color(0xFFFEE4E2);
      case ApplicationStatus.moreInfoRequired:
        return AppColors.amberBg;
    }
  }
}

/// Represents the registered partner user account.
class PartnerAccount {
  String fullName;
  String email;
  String phone;

  PartnerAccount({
    required this.fullName,
    required this.email,
    required this.phone,
  });
}

/// Daily opening and closing hours for operating hours card.
class OperatingHours {
  final String dayName;
  bool isOpen;
  String openTime;
  String closeTime;

  OperatingHours({
    required this.dayName,
    this.isOpen = true,
    this.openTime = '10:00 AM',
    this.closeTime = '10:00 PM',
  });
}

/// Complete restaurant onboarding application details.
class RestaurantApplication {
  String name;
  String category;
  String description;
  String contactNumber;
  String businessEmail;
  String contactPerson;
  String address;
  String city;
  List<OperatingHours> operatingHours;

  // Documents
  String? businessRegistrationFile;
  String? panVatFile;
  bool isPanOnly;
  String? ownerIdFile;
  List<String> restaurantPhotos;

  // Review Status & Timestamps
  ApplicationStatus status;
  String? adminMessage;
  DateTime? submittedAt;
  DateTime? reviewedAt;

  RestaurantApplication({
    this.name = '',
    this.category = 'Cafe & Lounge',
    this.description = '',
    this.contactNumber = '',
    this.businessEmail = '',
    this.contactPerson = '',
    this.address = '',
    this.city = 'Kathmandu',
    List<OperatingHours>? operatingHours,
    this.businessRegistrationFile,
    this.panVatFile,
    this.isPanOnly = false,
    this.ownerIdFile,
    List<String>? restaurantPhotos,
    this.status = ApplicationStatus.pending,
    this.adminMessage,
    this.submittedAt,
    this.reviewedAt,
  })  : operatingHours = operatingHours ??
            [
              OperatingHours(dayName: 'Sunday'),
              OperatingHours(dayName: 'Monday'),
              OperatingHours(dayName: 'Tuesday'),
              OperatingHours(dayName: 'Wednesday'),
              OperatingHours(dayName: 'Thursday'),
              OperatingHours(dayName: 'Friday'),
              OperatingHours(dayName: 'Saturday'),
            ],
        restaurantPhotos = restaurantPhotos ?? [];
}

/// Dashboard summary statistics model.
class DashboardSummary {
  final int todayBookings;
  final int upcomingBookings;
  final int activeReservations;
  final int tablesAvailable;
  final int tablesTotal;
  final int tablesOccupied;
  final int tablesReserved;
  final int newOrders;
  final int revenueToday;

  const DashboardSummary({
    required this.todayBookings,
    required this.upcomingBookings,
    required this.activeReservations,
    required this.tablesAvailable,
    required this.tablesTotal,
    required this.tablesOccupied,
    required this.tablesReserved,
    required this.newOrders,
    required this.revenueToday,
  });
}

/// Activity item type enum.
enum ActivityType {
  newBooking,
  cancellation,
  paymentConfirmed,
  newPreOrder,
  queueUpdate,
}

/// Recent activity item model.
class ActivityItem {
  final ActivityType type;
  final String message;
  final String relativeTime;
  final IconData icon;
  final Color iconColor;

  const ActivityItem({
    required this.type,
    required this.message,
    required this.relativeTime,
    required this.icon,
    required this.iconColor,
  });
}

/// Opening day model for weekly opening hours screen.
class OpeningDay {
  final int weekday; // 1 = Mon .. 7 = Sun
  final String dayName;
  bool isOpen;
  TimeOfDay openTime;
  TimeOfDay closeTime;

  OpeningDay({
    required this.weekday,
    required this.dayName,
    this.isOpen = true,
    this.openTime = const TimeOfDay(hour: 10, minute: 0),
    this.closeTime = const TimeOfDay(hour: 22, minute: 0),
  });
}

/// Special holiday/event opening hours model.
class SpecialDay {
  final String id;
  DateTime date;
  String label;
  bool isClosed;
  TimeOfDay openTime;
  TimeOfDay closeTime;

  SpecialDay({
    required this.id,
    required this.date,
    required this.label,
    this.isClosed = true,
    this.openTime = const TimeOfDay(hour: 10, minute: 0),
    this.closeTime = const TimeOfDay(hour: 18, minute: 0),
  });
}

/// Temporary closure / blocked time range model.
class Closure {
  final String id;
  DateTime start;
  DateTime end;
  String reason;
  String? note;
  String? targetTables;

  Closure({
    required this.id,
    required this.start,
    required this.end,
    required this.reason,
    this.note,
    this.targetTables,
  });
}

/// In-memory singleton session holding current partner data across screens.
class PartnerSession {
  PartnerSession._() {
    _loadMockPreRegisteredAccount();
  }
  static final PartnerSession instance = PartnerSession._();

  PartnerAccount? currentAccount;
  RestaurantApplication currentApplication = RestaurantApplication();

  DashboardSummary summary = const DashboardSummary(
    todayBookings: 18,
    upcomingBookings: 34,
    activeReservations: 6,
    tablesAvailable: 8,
    tablesTotal: 12,
    tablesOccupied: 4,
    tablesReserved: 3,
    newOrders: 5,
    revenueToday: 12500,
  );

  List<ActivityItem> recentActivities = [
    const ActivityItem(
      type: ActivityType.newBooking,
      message: 'New booking for 4 guests by Aayush (7:30 PM)',
      relativeTime: '5 min ago',
      icon: Icons.event_available_rounded,
      iconColor: AppColors.primaryOrange,
    ),
    const ActivityItem(
      type: ActivityType.paymentConfirmed,
      message: 'Payment of Rs. 2,400 confirmed for Table 3',
      relativeTime: '12 min ago',
      icon: Icons.payment_rounded,
      iconColor: AppColors.availabilityGreen,
    ),
    const ActivityItem(
      type: ActivityType.newPreOrder,
      message: 'Pre-order received: 2x Woodfired Pizzas (BK-1029)',
      relativeTime: '25 min ago',
      icon: Icons.receipt_long_rounded,
      iconColor: AppColors.amberText,
    ),
    const ActivityItem(
      type: ActivityType.cancellation,
      message: 'Booking BK-0941 cancelled by guest (Table 7)',
      relativeTime: '45 min ago',
      icon: Icons.cancel_outlined,
      iconColor: AppColors.errorRed,
    ),
    const ActivityItem(
      type: ActivityType.queueUpdate,
      message: 'Party of 2 added to walk-in waiting queue',
      relativeTime: '1 hr ago',
      icon: Icons.queue_rounded,
      iconColor: AppColors.burntOrange,
    ),
  ];

  List<SpecialDay> specialDays = [
    SpecialDay(
      id: 'sp_1',
      date: DateTime(2026, 12, 4),
      label: 'Staff Training Day',
      isClosed: true,
    ),
    SpecialDay(
      id: 'sp_2',
      date: DateTime(2026, 12, 31),
      label: "New Year's Eve Special",
      isClosed: false,
      openTime: const TimeOfDay(hour: 12, minute: 0),
      closeTime: const TimeOfDay(hour: 23, minute: 30),
    ),
  ];

  List<Closure> closures = [];

  bool isTwoFactorEnabled = false;
  bool notifyBookings = true;
  bool notifyOrders = true;
  bool notifyPayments = true;
  String selectedLanguage = 'English';

  /// Pre-registers verified account credentials for testing: cloud@cafe.com / cafecloud123
  void _loadMockPreRegisteredAccount() {
    currentAccount = PartnerAccount(
      fullName: 'Bishal Nepal',
      email: 'cloud@cafe.com',
      phone: '9801234567',
    );

    currentApplication = RestaurantApplication(
      name: 'Cloud Cafe',
      category: 'Cafe & Lounge',
      description:
          'Serene rooftop cafe in Thamel serving specialty coffee, artisan pizzas, and organic breakfast bowls with outdoor seating.',
      contactNumber: '9801234567',
      businessEmail: 'cloud@cafe.com',
      contactPerson: 'Bishal Nepal',
      address: 'Thamel Marg, Ward 26',
      city: 'Kathmandu',
      businessRegistrationFile: 'CloudCafe_Registration_2026.pdf',
      panVatFile: 'CloudCafe_PAN_102938.pdf',
      ownerIdFile: 'Bishal_Citizenship_ID.pdf',
      restaurantPhotos: [
        'assets/images/restaurant_1.jpg',
        'assets/images/restaurant_2.jpg',
        'assets/images/restaurant_3.jpg',
      ],
      status: ApplicationStatus.approved,
      submittedAt: DateTime.now().subtract(const Duration(days: 7)),
      reviewedAt: DateTime.now().subtract(const Duration(days: 5)),
    );
  }

  /// Evaluates whether the restaurant is currently "Open now", "Closed", or "Closed (temporary)".
  String getOperatingStatusText() {
    final now = DateTime.now();

    // Check active temporary closures
    for (var c in closures) {
      if (now.isAfter(c.start) && now.isBefore(c.end)) {
        return 'Closed (temporary)';
      }
    }

    if (currentApplication.status != ApplicationStatus.approved) {
      return currentApplication.status.label;
    }

    return 'Open now';
  }

  void resetSession() {
    currentAccount = null;
    currentApplication = RestaurantApplication();
    closures.clear();
    summary = const DashboardSummary(
      todayBookings: 0,
      upcomingBookings: 0,
      activeReservations: 0,
      tablesAvailable: 12,
      tablesTotal: 12,
      tablesOccupied: 0,
      tablesReserved: 0,
      newOrders: 0,
      revenueToday: 0,
    );
    recentActivities.clear();
  }
}
