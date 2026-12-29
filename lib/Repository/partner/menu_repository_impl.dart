import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../model/partner/menu_item.dart';
import 'menu_repository.dart';

class MenuRepositoryImpl implements MenuRepository {
  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;

  @override
  Stream<List<MenuItem>> watchMenu() async* {
    final currentUser = auth.currentUser;
    if (currentUser == null) {
      yield [];
      return;
    }

    final ref = firestore.collection("restaurants").doc(currentUser.uid).collection("menu");
    yield* ref.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return MenuItem(
          id: doc.id,
          name: data['name'] as String? ?? 'Menu Item',
          description: data['description'] as String? ?? '',
          price: (data['price'] as num?)?.toInt() ?? 0,
          photoPath: data['photoPath'] as String?,
          isChefSpecial: data['isChefSpecial'] as bool? ?? false,
        );
      }).toList();
    });
  }

  @override
  Future<List<MenuItem>> getMenu() async {
    final currentUser = auth.currentUser;
    if (currentUser == null) return [];

    final snapshot = await firestore.collection("restaurants").doc(currentUser.uid).collection("menu").get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return MenuItem(
        id: doc.id,
        name: data['name'] as String? ?? 'Menu Item',
        description: data['description'] as String? ?? '',
        price: (data['price'] as num?)?.toInt() ?? 0,
        photoPath: data['photoPath'] as String?,
        isChefSpecial: data['isChefSpecial'] as bool? ?? false,
      );
    }).toList();
  }

  @override
  Future<MenuItem> addItem(
    String name,
    int price, {
    String description = '',
    String? photoPath,
    bool isChefSpecial = false,
  }) async {
    final currentUser = auth.currentUser;
    if (currentUser == null) {
      throw Exception('Must be logged in to add menu item.');
    }

    final ref = firestore.collection("restaurants").doc(currentUser.uid).collection("menu");
    final docRef = await ref.add({
      'name': name.trim(),
      'price': price,
      'description': description.trim(),
      'photoPath': photoPath,
      'isChefSpecial': isChefSpecial,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return MenuItem(
      id: docRef.id,
      name: name.trim(),
      description: description.trim(),
      price: price,
      photoPath: photoPath,
      isChefSpecial: isChefSpecial,
    );
  }
}
