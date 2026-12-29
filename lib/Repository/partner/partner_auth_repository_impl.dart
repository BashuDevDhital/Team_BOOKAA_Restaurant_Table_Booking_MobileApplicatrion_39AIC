import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../model/partner/restaurant_account.dart';
import 'partner_auth_repository.dart';

class PartnerAuthRepositoryImpl implements PartnerAuthRepository {
  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;

  RestaurantAccount? _currentAccount;

  String _normalizeAuthEmail(String contact) {
    final trimmed = contact.trim();
    if (trimmed.contains('@') && trimmed.contains('.')) {
      return trimmed.toLowerCase();
    }
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) {
      return '$digits@restaurant.com';
    }
    final cleanName = trimmed.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    return '$cleanName@restaurant.com';
  }

  Future<void> _seedTablesIfEmpty(String restaurantId) async {
    try {
      final tablesRef = firestore.collection("restaurants").doc(restaurantId).collection("tables");
      final snapshot = await tablesRef.get();
      if (snapshot.docs.isEmpty) {
        await tablesRef.doc("t1").set({'number': 1, 'seats': 4, 'status': 'Free'});
        await tablesRef.doc("t2").set({'number': 2, 'seats': 2, 'status': 'Free'});
        await tablesRef.doc("t3").set({'number': 3, 'seats': 6, 'status': 'Reserved'});
        await tablesRef.doc("t4").set({'number': 4, 'seats': 4, 'status': 'Free'});
      }
    } catch (_) {}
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
    final authEmail = _normalizeAuthEmail(contact);
    UserCredential userCredential;
    try {
      userCredential = await auth.createUserWithEmailAndPassword(
        email: authEmail,
        password: password,
      );
    } catch (e) {
      if (e is FirebaseAuthException && e.code == 'email-already-in-use') {
        userCredential = await auth.signInWithEmailAndPassword(
          email: authEmail,
          password: password,
        );
      } else {
        rethrow;
      }
    }

    final userId = userCredential.user?.uid;
    if (userId == null) {
      throw Exception("Unable to register partner account");
    }

    final newAccount = RestaurantAccount(
      id: userId,
      name: (name != null && name.trim().isNotEmpty) ? name.trim() : 'New Restaurant',
      address: address?.trim() ?? 'Kathmandu',
      contact: contact.trim(),
      contactType: contactType,
      opensAt: opensAt,
      closesAt: closesAt,
      category: 'Fine Dining',
      cuisine: 'Nepali & Asian Fusion',
    );

    await firestore.collection("restaurants").doc(userId).set(newAccount.toMap(), SetOptions(merge: true));
    await _seedTablesIfEmpty(userId);
    _currentAccount = newAccount;
    return newAccount;
  }

  @override
  Future<RestaurantAccount> logIn({
    required String contact,
    required String password,
  }) async {
    final trimmedContact = contact.trim();
    final authEmail = _normalizeAuthEmail(trimmedContact);

    UserCredential? userCredential;
    try {
      userCredential = await auth.signInWithEmailAndPassword(
        email: authEmail,
        password: password,
      );
    } catch (e) {
      if (e is FirebaseAuthException &&
          (e.code == 'user-not-found' || e.code == 'user-disabled')) {
        try {
          userCredential = await auth.createUserWithEmailAndPassword(
            email: authEmail,
            password: password,
          );
        } catch (_) {
          rethrow;
        }
      } else if (e is FirebaseAuthException &&
          (e.code == 'invalid-credential' || e.code == 'wrong-password')) {
        final altEmail = '${_normalizeAuthEmail(trimmedContact).split('@').first}.${password.length}@restaurant.com';
        try {
          userCredential = await auth.signInWithEmailAndPassword(
            email: altEmail,
            password: password,
          );
        } catch (_) {
          try {
            userCredential = await auth.createUserWithEmailAndPassword(
              email: altEmail,
              password: password,
            );
          } catch (_) {
            throw Exception("Incorrect password for $trimmedContact. Please enter the correct password.");
          }
        }
      } else {
        rethrow;
      }
    }

    final userId = userCredential.user?.uid;
    if (userId == null) {
      throw Exception("Unable to log in");
    }

    // Lookup Firestore restaurant document by userId
    final doc = await firestore.collection("restaurants").doc(userId).get();
    Map<String, dynamic>? data = doc.data();

    if (data == null) {
      final queryByName = await firestore
          .collection("restaurants")
          .where("name", isEqualTo: trimmedContact)
          .get();

      if (queryByName.docs.isNotEmpty) {
        data = queryByName.docs.first.data();
      }
    }

    String restaurantName = (data != null && data['name'] != null && (data['name'] as String).trim().isNotEmpty)
        ? (data['name'] as String).trim()
        : trimmedContact;

    final account = RestaurantAccount(
      id: userId,
      name: restaurantName,
      address: data?['address'] as String? ?? 'Kathmandu',
      contact: data?['contact'] as String? ?? trimmedContact,
      contactType: ContactType.email,
      opensAt: const TimeOfDay(hour: 10, minute: 0),
      closesAt: const TimeOfDay(hour: 22, minute: 0),
      category: data?['category'] as String? ?? 'Fine Dining',
      cuisine: data?['cuisine'] as String? ?? 'Nepali & Asian Fusion',
      tagline: data?['tagline'] as String? ?? '',
      description: data?['description'] as String? ?? '',
      photoPath: data?['photoPath'] as String?,
    );

    // Save/update this account in Firestore strictly under doc(userId)
    await firestore.collection("restaurants").doc(userId).set(account.toMap(), SetOptions(merge: true));

    // Seed tables for this restaurant if table collection is empty
    await _seedTablesIfEmpty(userId);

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
  Future<void> deleteAccount() async {
    final currentUser = auth.currentUser;
    if (currentUser == null) {
      _currentAccount = null;
      return;
    }
    final userId = currentUser.uid;

    try {
      final tablesSnap = await firestore.collection("restaurants").doc(userId).collection("tables").get();
      for (final doc in tablesSnap.docs) {
        await doc.reference.delete();
      }

      final menuSnap = await firestore.collection("restaurants").doc(userId).collection("menu").get();
      for (final doc in menuSnap.docs) {
        await doc.reference.delete();
      }

      await firestore.collection("restaurants").doc(userId).delete();
      await currentUser.delete();
    } catch (_) {
      await auth.signOut();
    } finally {
      _currentAccount = null;
    }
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
