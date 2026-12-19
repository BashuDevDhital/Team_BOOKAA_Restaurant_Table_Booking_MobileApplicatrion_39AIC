import 'package:flutter/material.dart';
import '../../model/partner/restaurant_account.dart';

abstract class PartnerAuthRepository {
  /// Register a new restaurant account.
  Future<RestaurantAccount> signUp({
    required String name,
    required String address,
    required String contact,
    required ContactType contactType,
    required TimeOfDay opensAt,
    required TimeOfDay closesAt,
    required String password,
  });

  /// Log in with email or phone and password.
  Future<RestaurantAccount> logIn({
    required String contact,
    required String password,
  });

  /// Log out the currently authenticated restaurant partner.
  Future<void> logOut();

  /// Retrieve the current logged-in account, or null if unauthenticated.
  Future<RestaurantAccount?> getCurrentAccount();

  /// Update account details.
  Future<RestaurantAccount> updateAccount(RestaurantAccount account);
}
