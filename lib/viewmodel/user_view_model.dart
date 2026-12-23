import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../model/user_model.dart';
import '../repository/user_repo.dart';

class UserViewModel extends ChangeNotifier {
  final UserRepo _userRepo;

  UserViewModel({required UserRepo userRepo}) : _userRepo = userRepo {
    _initCurrentUser();
  }

  Future<void> _initCurrentUser() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      _userId = currentUser.uid;
      try {
        final model = await _userRepo.getUserById(currentUser.uid);
        _users = model;
        notifyListeners();
      } catch (_) {
        _users = UserModel(
          id: currentUser.uid,
          name: currentUser.displayName ?? currentUser.email?.split('@').first ?? 'User',
          contact: '',
          email: currentUser.email ?? '',
        );
        notifyListeners();
      }
    }
  }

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

  String? _userId = "";
  String? get userId => _userId;

  void setUserId(String? value) {
    _userId = value;
    notifyListeners();
  }

  List<UserModel> _allUsers = [];
  List<UserModel> get allUsers => _allUsers;

  UserModel? _users;
  UserModel? get users => _users;

  String _cleanErrorMessage(dynamic e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'This email address is already registered. Please log in.';
        case 'invalid-email':
          return 'The email address is invalid.';
        case 'operation-not-allowed':
          return 'Email/password accounts are not enabled in Firebase Console.';
        case 'weak-password':
          return 'The password is too weak.';
        case 'user-not-found':
          return 'No user found with this email.';
        case 'wrong-password':
          return 'Incorrect password.';
        case 'invalid-credential':
          return 'Invalid email or password.';
        default:
          return e.message ?? e.toString();
      }
    } else if (e is FirebaseException) {
      return e.message ?? e.toString();
    }
    return e.toString().replaceAll('Exception: ', '');
  }

  Future<void> getUserById(String id) async {
    setLoading(true);
    setError(null);
    try {
      final model = await _userRepo.getUserById(id);
      _users = model;
    } catch (e) {
      setError(_cleanErrorMessage(e));
    } finally {
      setLoading(false);
    }
  }

  Future<void> getAllUser() async {
    setLoading(true);
    setError(null);
    try {
      final model = await _userRepo.getAllUser();
      _allUsers = model;
    } catch (e) {
      setError(_cleanErrorMessage(e));
    } finally {
      setLoading(false);
    }
  }

  Future<bool> login(String email, String password) async {
    setLoading(true);
    setError(null);
    try {
      final uid = await _userRepo.login(email, password);
      setUserId(uid);
      try {
        final model = await _userRepo.getUserById(uid);
        _users = model;
      } catch (_) {
        final authUser = FirebaseAuth.instance.currentUser;
        _users = UserModel(
          id: uid,
          name: authUser?.displayName ?? authUser?.email?.split('@').first ?? 'User',
          contact: '',
          email: authUser?.email ?? email,
        );
      }
      return true;
    } catch (e) {
      setError(_cleanErrorMessage(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> register(String email, String password) async {
    setLoading(true);
    setError(null);
    try {
      final uid = await _userRepo.register(email, password);
      setUserId(uid);
      return true;
    } catch (e) {
      setError(_cleanErrorMessage(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> forgetPassword(String email) async {
    setLoading(true);
    setError(null);
    try {
      await _userRepo.forgetPassword(email);
      return true;
    } catch (e) {
      setError(_cleanErrorMessage(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> signOut() async {
    setLoading(true);
    setError(null);
    try {
      await _userRepo.signOut();
      _users = null;
      _userId = null;
      return true;
    } catch (e) {
      setError(_cleanErrorMessage(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> addUser(String id, UserModel model) async {
    setLoading(true);
    setError(null);
    try {
      await _userRepo.addUser(id, model);
      _users = model;
      return true;
    } catch (e) {
      setError(_cleanErrorMessage(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> updateUser(String id, UserModel model) async {
    setLoading(true);
    setError(null);
    try {
      await _userRepo.updateUser(id, model);
      _users = model;
      return true;
    } catch (e) {
      setError(_cleanErrorMessage(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> deleteUser(String id) async {
    setLoading(true);
    setError(null);
    try {
      await _userRepo.deleteUser(id);
      _users = null;
      return true;
    } catch (e) {
      setError(_cleanErrorMessage(e));
      return false;
    } finally {
      setLoading(false);
    }
  }
}
