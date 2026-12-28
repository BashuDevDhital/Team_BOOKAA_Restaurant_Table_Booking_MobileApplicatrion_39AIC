import 'dart:async';
import 'package:flutter/material.dart';
import '../../../model/partner/restaurant_account.dart';
import '../partner_auth_repository.dart';

/// In-memory mock implementation of [PartnerAuthRepository].
///
/// TODO: Replace with real backend API integration (e.g., Firebase Auth / REST API).
class MockPartnerAuthRepository implements PartnerAuthRepository {
  // In-memory list of registered accounts
  final List<RestaurantAccount> _accounts = [];

  // Map of normalized contact -> password (kept private inside mock)
  final Map<String, String> _passwords = {};

  RestaurantAccount? _currentAccount;

  MockPartnerAuthRepository() {
    // Seeded demo account
    const demoAccount = RestaurantAccount(
      id: 'rest_demo_001',
      name: 'Cloud Cafe',
      address: 'Thamel Marg, Ward 26, Kathmandu',
      contact: 'cloud@cafe.com',
      contactType: ContactType.email,
      opensAt: TimeOfDay(hour: 10, minute: 0),
      closesAt: TimeOfDay(hour: 22, minute: 0),
      photoPath: null,
    );
    _accounts.add(demoAccount);
    _passwords[_normalizeContact('cloud@cafe.com')] = 'cloud1234';
  }

  String _normalizeContact(String contact) {
    return contact.trim().toLowerCase();
  }

  @override
  Future<RestaurantAccount> signUp({
    String? name,
    String? address,
    required String contact,
    ContactType contactType = ContactType.email,
    TimeOfDay opensAt = const TimeOfDay(hour: 10, minute: 0),
    TimeOfDay closesAt = const TimeOfDay(hour: 22, minute: 0),
    required String password,
  }) async {
    // TODO: Replace 400ms delay with actual network request to backend
    await Future.delayed(const Duration(milliseconds: 400));

    final normalized = _normalizeContact(contact);
    final exists = _accounts.any(
      (acc) => _normalizeContact(acc.contact) == normalized,
    );

    if (exists) {
      throw Exception('An account with this email/phone already exists.');
    }

    final newAccount = RestaurantAccount(
      id: 'rest_${DateTime.now().millisecondsSinceEpoch}',
      name: (name != null && name.trim().isNotEmpty) ? name.trim() : 'New Restaurant',
      address: address?.trim() ?? '',
      contact: contact.trim(),
      contactType: contactType,
      opensAt: opensAt,
      closesAt: closesAt,
    );

    _accounts.add(newAccount);
    _passwords[normalized] = password;
    _currentAccount = newAccount;

    return newAccount;
  }

  @override
  Future<RestaurantAccount> logIn({
    required String contact,
    required String password,
  }) async {
    // TODO: Replace 400ms delay with actual backend authentication call
    await Future.delayed(const Duration(milliseconds: 400));

    final normalized = _normalizeContact(contact);
    final storedPassword = _passwords[normalized];

    if (storedPassword == null || storedPassword != password) {
      throw Exception('Wrong email/phone or password');
    }

    final account = _accounts.firstWhere(
      (acc) => _normalizeContact(acc.contact) == normalized,
    );

    _currentAccount = account;
    return account;
  }

  @override
  Future<void> forgetPassword(String email) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<void> logOut() async {
    // TODO: Replace 300ms delay with backend logout API call
    await Future.delayed(const Duration(milliseconds: 300));
    _currentAccount = null;
  }

  @override
  Future<RestaurantAccount?> getCurrentAccount() async {
    // TODO: Replace 300ms delay with session validation call
    await Future.delayed(const Duration(milliseconds: 300));
    return _currentAccount;
  }

  @override
  Future<RestaurantAccount> updateAccount(RestaurantAccount account) async {
    // TODO: Replace 400ms delay with backend update API call
    await Future.delayed(const Duration(milliseconds: 400));

    final index = _accounts.indexWhere((acc) => acc.id == account.id);
    if (index != -1) {
      _accounts[index] = account;
      if (_currentAccount?.id == account.id) {
        _currentAccount = account;
      }
    }
    return account;
  }
}
