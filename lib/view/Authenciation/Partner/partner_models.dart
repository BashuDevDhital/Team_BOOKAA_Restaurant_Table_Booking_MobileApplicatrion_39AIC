import 'package:flutter/material.dart';
import '../Widgets/app_theme.dart';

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
    this.category = 'Cafe',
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

/// In-memory singleton session holding current partner data across screens.
class PartnerSession {
  PartnerSession._();
  static final PartnerSession instance = PartnerSession._();

  PartnerAccount? currentAccount;
  RestaurantApplication currentApplication = RestaurantApplication();

  void resetSession() {
    currentAccount = null;
    currentApplication = RestaurantApplication();
  }

  // TODO: Replace in-memory session persistence with Flask backend REST API calls.
}
