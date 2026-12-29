import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../model/partner/restaurant_account.dart' show ContactType, RestaurantAccount;
import '../../Repository/partner/partner_auth_repository.dart';

class PartnerAuthViewModel extends ChangeNotifier {
  final PartnerAuthRepository _repository;

  PartnerAuthViewModel({required PartnerAuthRepository repository})
      : _repository = repository;

  RestaurantAccount? _currentAccount;
  RestaurantAccount? get currentAccount => _currentAccount;

  bool _loading = false;
  bool get loading => _loading;

  void setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  String? _error = "";
  String? get error => _error;

  void setError(String? value) {
    _error = value;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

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
    // Accept restaurant names or handles (e.g. "Thapa Restaurant")
    if (trimmed.length >= 2) {
      return ContactType.email;
    }
    return null;
  }

  String? validateContact(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Restaurant name, email address or phone number is required';
    }
    final type = parseContactType(value);
    if (type == null) {
      return 'Enter a valid restaurant name, email or 10-digit mobile number';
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

  String? validateConfirmPassword(String? password, String? confirmPassword) {
    if (confirmPassword == null || confirmPassword.isEmpty) {
      return 'Please confirm your password';
    }
    if (password != confirmPassword) {
      return 'Passwords do not match';
    }
    return null;
  }

  // --- Auth Actions ---

  Future<bool> signUp({
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final contactErr = validateContact(email);
    final passErr = validatePassword(password);
    final confirmErr = validateConfirmPassword(password, confirmPassword);

    if (contactErr != null || passErr != null || confirmErr != null) {
      setError('Please fix the errors in the form.');
      return false;
    }

    final contactType = parseContactType(email)!;

    setLoading(true);
    setError(null);
    try {
      final account = await _repository.signUp(
        contact: email,
        contactType: contactType,
        password: password,
      );
      _currentAccount = account;
      return true;
    } catch (e) {
      if (e is FirebaseAuthException) {
        setError(e.message ?? e.toString());
      } else {
        setError(e.toString().replaceAll('Exception: ', ''));
      }
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> logIn({
    required String contact,
    required String password,
  }) async {
    final contactErr = validateContact(contact);
    final passErr = password.isEmpty ? 'Password is required' : null;

    if (contactErr != null || passErr != null) {
      setError(contactErr ?? passErr);
      return false;
    }

    setLoading(true);
    setError(null);
    try {
      final account = await _repository.logIn(
        contact: contact,
        password: password,
      );
      _currentAccount = account;
      return true;
    } catch (e) {
      String msg = e.toString().replaceAll('Exception: ', '');
      if (e is FirebaseAuthException) {
        if (e.code == 'invalid-credential' || e.code == 'wrong-password') {
          msg = 'Incorrect password or credentials. Please check your password.';
        } else if (e.code == 'user-not-found') {
          msg = 'No restaurant account found. Please check your entry or register.';
        } else if (e.code == 'email-already-in-use') {
          msg = 'An account with this email/restaurant handle already exists.';
        } else {
          msg = e.message ?? 'Authentication error. Please check your login credentials.';
        }
      }
      setError(msg);
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<RestaurantAccount?> loadCurrentAccount() async {
    setLoading(true);
    setError(null);
    try {
      final account = await _repository.getCurrentAccount();
      _currentAccount = account;
      return account;
    } catch (e) {
      if (e is FirebaseAuthException) {
        setError(e.message ?? e.toString());
      } else {
        setError(e.toString().replaceAll('Exception: ', ''));
      }
      return null;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> forgetPassword(String email) async {
    final contactErr = validateContact(email);
    if (contactErr != null) {
      setError('Please enter a valid email address.');
      return false;
    }

    setLoading(true);
    setError(null);
    try {
      await _repository.forgetPassword(email);
      return true;
    } catch (e) {
      if (e is FirebaseAuthException) {
        setError(e.message ?? e.toString());
      } else {
        setError(e.toString().replaceAll('Exception: ', ''));
      }
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> updateAccount({
    required String name,
    required String address,
    required String contact,
    required TimeOfDay opensAt,
    required TimeOfDay closesAt,
    String? category,
    String? cuisine,
    String? tagline,
    String? description,
    String? speciality,
    String? photoPath,
    List<String>? photos,
  }) async {
    final nameErr = validateName(name);
    final addrErr = validateAddress(address);
    final contactErr = validateContact(contact);
    final hoursErr = validateOpeningHours(opensAt, closesAt);

    if (nameErr != null ||
        addrErr != null ||
        contactErr != null ||
        hoursErr != null) {
      setError('Please fix the errors in the form.');
      return false;
    }

    final contactType = parseContactType(contact)!;

    setLoading(true);
    setError(null);
    try {
      final base = _currentAccount ??
          RestaurantAccount(
            id: 'rest_${DateTime.now().millisecondsSinceEpoch}',
            name: name,
            category: category ?? 'Fine Dining',
            cuisine: cuisine ?? 'CASUAL DINING',
            address: address,
            contact: contact,
            contactType: contactType,
            opensAt: opensAt,
            closesAt: closesAt,
            tagline: tagline ?? '',
            description: description ?? '',
            speciality: speciality ?? '',
            photoPath: photoPath,
            photos: photos ?? [],
          );

      final updated = base.copyWith(
        name: name,
        category: category ?? base.category,
        cuisine: cuisine ?? base.cuisine,
        address: address,
        contact: contact,
        contactType: contactType,
        opensAt: opensAt,
        closesAt: closesAt,
        tagline: tagline ?? base.tagline,
        description: description ?? base.description,
        speciality: speciality ?? base.speciality,
        photoPath: photoPath ?? base.photoPath,
        photos: photos ?? base.photos,
      );

      final result = await _repository.updateAccount(updated);
      _currentAccount = result;
      return true;
    } catch (e) {
      if (e is FirebaseAuthException) {
        setError(e.message ?? e.toString());
      } else {
        setError(e.toString().replaceAll('Exception: ', ''));
      }
      return false;
    } finally {
      setLoading(false);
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
    setLoading(true);
    setError(null);
    try {
      await _repository.logOut();
      _currentAccount = null;
    } catch (e) {
      if (e is FirebaseAuthException) {
        setError(e.message ?? e.toString());
      } else {
        setError(e.toString().replaceAll('Exception: ', ''));
      }
    } finally {
      setLoading(false);
    }
  }

  Future<bool> deleteAccount() async {
    setLoading(true);
    setError(null);
    try {
      await _repository.deleteAccount();
      _currentAccount = null;
      notifyListeners();
      return true;
    } catch (e) {
      if (e is FirebaseAuthException) {
        setError(e.message ?? e.toString());
      } else {
        setError(e.toString().replaceAll('Exception: ', ''));
      }
      return false;
    } finally {
      setLoading(false);
    }
  }
}
