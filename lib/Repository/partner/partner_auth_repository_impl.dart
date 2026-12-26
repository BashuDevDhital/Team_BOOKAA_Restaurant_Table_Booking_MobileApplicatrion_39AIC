import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../model/partner/restaurant_account.dart';
import 'partner_auth_repository.dart';

class PartnerAuthRepositoryImpl implements PartnerAuthRepository {
  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;

  RestaurantAccount? _currentAccount;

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
    final userCredential = await auth.createUserWithEmailAndPassword(
      email: contact,
      password: password,
    );
    final userId = userCredential.user?.uid;
    if (userId == null) {
      throw Exception("Unable to register partner account");
    }

    final newAccount = RestaurantAccount(
      id: userId,
      name: (name != null && name.trim().isNotEmpty) ? name.trim() : 'New Restaurant',
      address: address?.trim() ?? '',
      contact: contact.trim(),
      contactType: contactType,
      opensAt: opensAt,
      closesAt: closesAt,
    );

    await firestore.collection("restaurants").doc(userId).set(newAccount.toMap());
    _currentAccount = newAccount;
    return newAccount;
  }

  @override
  Future<RestaurantAccount> logIn({
    required String contact,
    required String password,
  }) async {
    final userCredential = await auth.signInWithEmailAndPassword(
      email: contact,
      password: password,
    );
    final userId = userCredential.user?.uid;
    if (userId == null) {
      throw Exception("Unable to log in");
    }

    final doc = await firestore.collection("restaurants").doc(userId).get();
    final data = doc.data();

    if (data == null) {
      final defaultAccount = RestaurantAccount(
        id: userId,
        name: 'Restaurant',
        address: '',
        contact: contact,
        contactType: ContactType.email,
        opensAt: const TimeOfDay(hour: 10, minute: 0),
        closesAt: const TimeOfDay(hour: 22, minute: 0),
      );
      await firestore.collection("restaurants").doc(userId).set(defaultAccount.toMap());
      _currentAccount = defaultAccount;
      return defaultAccount;
    }

    final account = RestaurantAccount.fromMap(data);
    _currentAccount = account;
    return account;
  }

  @override
  Future<void> forgetPassword(String email) async {
    return await auth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> logOut() async {
    await auth.signOut();
    _currentAccount = null;
  }

  @override
  Future<RestaurantAccount?> getCurrentAccount() async {
    final currentUser = auth.currentUser;
    if (currentUser == null) {
      _currentAccount = null;
      return null;
    }
    if (_currentAccount != null && _currentAccount!.id == currentUser.uid) {
      return _currentAccount;
    }
    final doc = await firestore.collection("restaurants").doc(currentUser.uid).get();
    final data = doc.data();
    if (data != null) {
      _currentAccount = RestaurantAccount.fromMap(data);
      return _currentAccount;
    }
    return null;
  }

  @override
  Future<RestaurantAccount> updateAccount(RestaurantAccount account) async {
    await firestore.collection("restaurants").doc(account.id).update(account.toMap());
    _currentAccount = account;
    return account;
  }
}
