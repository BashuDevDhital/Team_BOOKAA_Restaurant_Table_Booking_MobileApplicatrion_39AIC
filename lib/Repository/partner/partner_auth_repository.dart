import 'package:flutter/material.dart';
import '../../model/partner/restaurant_account.dart';

abstract class PartnerAuthRepository {
  Future<RestaurantAccount> signUp({
    String? name,
    String? address,
    required String contact,
    ContactType contactType = ContactType.email,
    TimeOfDay opensAt = const TimeOfDay(hour: 10, minute: 0),
    TimeOfDay closesAt = const TimeOfDay(hour: 22, minute: 0),
    required String password,
  });

  Future<RestaurantAccount> logIn({
    required String contact,
    required String password,
  });

  Future<void> forgetPassword(String email);

  Future<void> logOut();

  Future<void> deleteAccount();

  Future<RestaurantAccount?> getCurrentAccount();

  Future<RestaurantAccount> updateAccount(RestaurantAccount account);
}
