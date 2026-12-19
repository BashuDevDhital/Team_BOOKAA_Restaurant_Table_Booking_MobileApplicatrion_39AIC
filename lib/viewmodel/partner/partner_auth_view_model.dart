// ignore_for_file: prefer_initializing_formals
import 'package:flutter/material.dart';
import '../../model/partner/restaurant_account.dart';
import '../../Repository/partner/partner_auth_repository.dart';

enum ViewState { idle, loading, success, error }

class PartnerAuthViewModel extends ChangeNotifier {
  final PartnerAuthRepository _repository;

  PartnerAuthViewModel({required PartnerAuthRepository repository})
      : _repository = repository;

  RestaurantAccount? _currentAccount;
  RestaurantAccount? get currentAccount => _currentAccount;

  ViewState _state = ViewState.idle;
  ViewState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  void _setState(ViewState newState, [String? errorMsg]) {
    _state = newState;
    _errorMessage = errorMsg;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage != null || _state == ViewState.error) {
      _state = ViewState.idle;
      _errorMessage = null;
      notifyListeners();
    }
  }

  // --- Validation Helpers ---

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Restaurant name is required';
    }
    return null;
  }

  String? validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Restaurant address is required';
    }
    return null;
  }

  ContactType? parseContactType(String contact) {
    final trimmed = contact.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.contains('@') && trimmed.contains('.')) {
      return ContactType.email;
    }
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10 && (digits.startsWith('97') || digits.startsWith('98'))) {
      return ContactType.phone;
    }
    return null;
  }

  String? validateContact(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address or phone number is required';
    }
    final type = parseContactType(value);
    if (type == null) {
      return 'Enter a valid email address or 10-digit Nepal mobile number (starting with 97 or 98)';
    }
    return null;
  }

  String? validateOpeningHours(TimeOfDay opens, TimeOfDay closes) {
    if (opens.hour == closes.hour && opens.minute == closes.minute) {
      return 'Opening and closing times cannot be equal';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  // --- Auth Actions ---

  Future<bool> signUp({
    required String name,
    required String address,
    required String contact,
    required TimeOfDay opensAt,
    required TimeOfDay closesAt,
    required String password,
  }) async {
    final nameErr = validateName(name);
    final addrErr = validateAddress(address);
    final contactErr = validateContact(contact);
    final hoursErr = validateOpeningHours(opensAt, closesAt);
    final passErr = validatePassword(password);

    if (nameErr != null ||
        addrErr != null ||
        contactErr != null ||
        hoursErr != null ||
        passErr != null) {
      _setState(ViewState.error, 'Please fix the errors in the form.');
      return false;
    }

    final contactType = parseContactType(contact)!;

    _setState(ViewState.loading);
    try {
      final account = await _repository.signUp(
        name: name,
        address: address,
        contact: contact,
        contactType: contactType,
        opensAt: opensAt,
        closesAt: closesAt,
        password: password,
      );
      _currentAccount = account;
      _setState(ViewState.success);
      return true;
    } catch (e) {
      final msg = e.toString().replaceAll('Exception: ', '');
      _setState(ViewState.error, msg);
      return false;
    }
  }

  Future<bool> logIn({
    required String contact,
    required String password,
  }) async {
    final contactErr = validateContact(contact);
    final passErr = password.isEmpty ? 'Password is required' : null;

    if (contactErr != null || passErr != null) {
      _setState(ViewState.error, contactErr ?? passErr);
      return false;
    }

    _setState(ViewState.loading);
    try {
      final account = await _repository.logIn(
        contact: contact,
        password: password,
      );
      _currentAccount = account;
      _setState(ViewState.success);
      return true;
    } catch (e) {
      final msg = e.toString().replaceAll('Exception: ', '');
      _setState(ViewState.error, msg);
      return false;
    }
  }

  Future<bool> updateAccount({
    required String name,
    required String address,
    required String contact,
    required TimeOfDay opensAt,
    required TimeOfDay closesAt,
    String? photoPath,
  }) async {
    final nameErr = validateName(name);
    final addrErr = validateAddress(address);
    final contactErr = validateContact(contact);
    final hoursErr = validateOpeningHours(opensAt, closesAt);

    if (nameErr != null ||
        addrErr != null ||
        contactErr != null ||
        hoursErr != null) {
      _setState(ViewState.error, 'Please fix the errors in the form.');
      return false;
    }

    final contactType = parseContactType(contact)!;

    _setState(ViewState.loading);
    try {
      final base = _currentAccount ??
          RestaurantAccount(
            id: 'rest_${DateTime.now().millisecondsSinceEpoch}',
            name: name,
            address: address,
            contact: contact,
            contactType: contactType,
            opensAt: opensAt,
            closesAt: closesAt,
            photoPath: photoPath,
          );

      final updated = base.copyWith(
        name: name,
        address: address,
        contact: contact,
        contactType: contactType,
        opensAt: opensAt,
        closesAt: closesAt,
        photoPath: photoPath ?? base.photoPath,
      );

      final result = await _repository.updateAccount(updated);
      _currentAccount = result;
      _setState(ViewState.success);
      return true;
    } catch (e) {
      final msg = e.toString().replaceAll('Exception: ', '');
      _setState(ViewState.error, msg);
      return false;
    }
  }

  Future<void> updatePhotoPath(String? path) async {
    if (_currentAccount != null) {
      final updated = _currentAccount!.copyWith(photoPath: path);
      try {
        final result = await _repository.updateAccount(updated);
        _currentAccount = result;
        notifyListeners();
      } catch (_) {}
    }
  }

  Future<void> logOut() async {
    _setState(ViewState.loading);
    try {
      await _repository.logOut();
      _currentAccount = null;
      _setState(ViewState.idle);
    } catch (e) {
      final msg = e.toString().replaceAll('Exception: ', '');
      _setState(ViewState.error, msg);
    }
  }
}
