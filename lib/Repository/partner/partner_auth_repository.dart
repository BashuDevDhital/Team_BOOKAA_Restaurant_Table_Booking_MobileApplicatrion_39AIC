import 'package:flutter/material.dart';
import '../../model/partner/restaurant_account.dart';

abstract class PartnerAuthRepository {

  Future<RestaurantAccount> signUp({
    required String name,
    required String address,
    required String contact,
    required ContactType contactType,
    required TimeOfDay opensAt,
    required TimeOfDay closesAt,
    required String password,
  });


  Future<RestaurantAccount> logIn({
    required String contact,
    required String password,
  });


  Future<void> logOut();


  Future<RestaurantAccount?> getCurrentAccount();


  Future<RestaurantAccount> updateAccount(RestaurantAccount account);
}
