import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../model/partner/restaurant_table.dart';
import '../../model/partner/table_overview.dart';
import 'table_repository.dart';

class TableRepositoryImpl implements TableRepository {
  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;

  String get _currentPartnerId {
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      throw Exception("Restaurant partner is not logged in");
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _tablesRef(String partnerId) {
    return firestore.collection("restaurants").doc(partnerId).collection("tables");
  }

  @override
  Stream<List<TableOverview>> watchOverview() async* {
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      yield [];
      return;
    }
    yield* _tablesRef(uid).snapshots().map((snapshot) {
      final tables = snapshot.docs.map((doc) => RestaurantTable.fromMap(doc.data())).toList();
      tables.sort((a, b) => a.number.compareTo(b.number));
      return tables.map((t) => TableOverview(table: t, reservations: [], queue: [])).toList();
    });
  }

  @override
  Future<List<TableOverview>> getOverview() async {
    final uid = auth.currentUser?.uid;
    if (uid == null) return [];
    final snapshot = await _tablesRef(uid).get();
    final tables = snapshot.docs.map((doc) => RestaurantTable.fromMap(doc.data())).toList();
    tables.sort((a, b) => a.number.compareTo(b.number));
    return tables.map((t) => TableOverview(table: t, reservations: [], queue: [])).toList();
  }

  @override
  Stream<List<RestaurantTable>> watchTables() async* {
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      yield [];
      return;
    }
    yield* _tablesRef(uid).snapshots().map((snapshot) {
      final tables = snapshot.docs.map((doc) => RestaurantTable.fromMap(doc.data())).toList();
      tables.sort((a, b) => a.number.compareTo(b.number));
      return tables;
    });
  }

  @override
  Future<List<RestaurantTable>> getTables() async {
    final uid = auth.currentUser?.uid;
    if (uid == null) return [];
    final snapshot = await _tablesRef(uid).get();
    final tables = snapshot.docs.map((doc) => RestaurantTable.fromMap(doc.data())).toList();
    tables.sort((a, b) => a.number.compareTo(b.number));
    return tables;
  }

  @override
  Future<RestaurantTable> addTable(int number, int seats) async {
    final uid = _currentPartnerId;
    final existingSnapshot = await _tablesRef(uid).where('number', isEqualTo: number).get();
    if (existingSnapshot.docs.isNotEmpty) {
      throw Exception('Table number $number already exists.');
    }
    final docRef = _tablesRef(uid).doc();
    final newTable = RestaurantTable(
      id: docRef.id,
      number: number,
      seats: seats,
    );
    await docRef.set(newTable.toMap());
    return newTable;
  }

  @override
  Future<void> removeTable(String tableId) async {
    final uid = _currentPartnerId;
    await _tablesRef(uid).doc(tableId).delete();
  }
}
