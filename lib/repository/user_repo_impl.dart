import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../model/user_model.dart';
import 'user_repo.dart';

class UserRepoImpl implements UserRepo {
  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;

  @override
  Future<void> addUser(String id, UserModel model) async {
    final uid = id.isNotEmpty ? id : (auth.currentUser?.uid ?? '');
    if (uid.isEmpty) {
      throw Exception("User ID is required to save user data.");
    }
    model.id = uid;

    try {
      if (auth.currentUser != null && model.name.isNotEmpty) {
        await auth.currentUser!.updateDisplayName(model.name);
      }
    } catch (_) {}

    debugPrint("Firestore addUser: docId=$uid, data=${model.toMap()}");
    try {
      await firestore.collection("users").doc(uid).set(model.toMap());
      debugPrint("Firestore addUser SUCCESS for docId=$uid");
    } catch (e) {
      debugPrint("Firestore addUser ERROR: $e");
      rethrow;
    }
  }

  @override
  Future<void> deleteUser(String id) async {
    final uid = id.isNotEmpty ? id : (auth.currentUser?.uid ?? '');
    if (uid.isEmpty) return;
    return await firestore.collection("users").doc(uid).delete();
  }

  @override
  Future<void> updateUser(String id, UserModel model) async {
    final uid = id.isNotEmpty ? id : (auth.currentUser?.uid ?? '');
    if (uid.isEmpty) {
      throw Exception("User ID is required to update user data.");
    }
    model.id = uid;
    try {
      if (auth.currentUser != null && model.name.isNotEmpty) {
        await auth.currentUser!.updateDisplayName(model.name);
      }
    } catch (_) {}
    return await firestore.collection("users").doc(uid).update(model.toMap());
  }

  @override
  Future<void> signOut() async {
    return await auth.signOut();
  }

  @override
  Future<void> forgetPassword(String email) async {
    return await auth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<List<UserModel>> getAllUser() async {
    final user = await firestore.collection("users").get();
    final List<UserModel> allUsers = [];

    for (int i = 0; i < user.docs.length; i++) {
      allUsers.add(UserModel.fromMap(user.docs[i].data()));
    }
    return allUsers;
  }

  @override
  Future<UserModel> getUserById(String id) async {
    final uid = id.isNotEmpty ? id : (auth.currentUser?.uid ?? '');
    if (uid.isEmpty) {
      throw Exception("User ID is required to fetch user data.");
    }
    final user = await firestore.collection("users").doc(uid).get();
    final data = user.data();

    if (data == null) {
      throw Exception("unable to fetch data");
    }
    return UserModel.fromMap(data);
  }

  @override
  Future<String> login(String email, String password) async {
    final user = await auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final userId = user.user?.uid;
    if (userId == null) {
      throw Exception("unable to login");
    }
    return userId;
  }

  @override
  Future<String> register(String email, String password) async {
    final user = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final userId = user.user?.uid;
    if (userId == null) {
      throw Exception("unable to register");
    }
    return userId;
  }
}
