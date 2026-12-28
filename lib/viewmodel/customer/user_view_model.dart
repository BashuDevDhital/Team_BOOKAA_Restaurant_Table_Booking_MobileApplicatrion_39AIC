import 'package:flutter/material.dart';
import '../../model/customer/user_model.dart';
import '../../Repository/customer/user_repo.dart';

class UserViewModel extends ChangeNotifier {
  final UserRepo _userRepo;

  UserViewModel({required UserRepo userRepo}) : _userRepo = userRepo;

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

  Future<void> getUserById(String id) async {
    setLoading(true);
    setError(null);
    try {
      final model = await _userRepo.getUserById(id);
      _users = model;
      _userId = id;
    } catch (e) {
      setError(e.toString().replaceAll("Exception: ", ""));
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
      setError(e.toString().replaceAll("Exception: ", ""));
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
      } catch (_) {}
      return true;
    } catch (e) {
      setError(e.toString().replaceAll("Exception: ", ""));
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
      setError(e.toString().replaceAll("Exception: ", ""));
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
      setError(e.toString().replaceAll("Exception: ", ""));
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
      setError(e.toString().replaceAll("Exception: ", ""));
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
      setError(e.toString().replaceAll("Exception: ", ""));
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
      setError(e.toString().replaceAll("Exception: ", ""));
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
      setError(e.toString().replaceAll("Exception: ", ""));
      return false;
    } finally {
      setLoading(false);
    }
  }
}
