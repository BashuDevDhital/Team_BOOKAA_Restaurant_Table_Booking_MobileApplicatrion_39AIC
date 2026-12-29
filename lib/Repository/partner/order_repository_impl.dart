import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../model/partner/pre_order.dart';
import 'order_repository.dart';

class OrderRepositoryImpl implements OrderRepository {
  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;

  DateTime _parseDateTime(dynamic dateVal) {
    if (dateVal == null) return DateTime.now();
    if (dateVal is Timestamp) return dateVal.toDate();
    if (dateVal is String) {
      try {
        return DateTime.parse(dateVal);
      } catch (_) {}
    }
    return DateTime.now();
  }

  List<PreOrder> _mapSnapshotToPreOrders(
    List<QueryDocumentSnapshot> docs,
    String partnerUid,
    String partnerName,
  ) {
    final List<PreOrder> orders = [];

    for (final doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final rId = (data['restaurantId'] as String? ?? '').trim();
      final rName = (data['restaurantName'] as String? ?? '').trim().toLowerCase();

      final isMatch = (partnerUid.isNotEmpty && rId == partnerUid) ||
          (partnerName.isNotEmpty && rName == partnerName.toLowerCase());

      if (!isMatch) continue;

      final itemsRaw = data['items'] as List? ?? data['preOrderItems'] as List? ?? [];
      final List<PreOrderItem> items = [];

      for (final rawItem in itemsRaw) {
        if (rawItem is Map<String, dynamic>) {
          final name = rawItem['name'] as String? ?? 'Menu Item';
          final qty = (rawItem['quantity'] as num?)?.toInt() ?? 1;
          final price = (rawItem['unitPrice'] as num?)?.toDouble() ?? 250.0;
          items.add(PreOrderItem(name: name, quantity: qty, unitPrice: price));
        }
      }

      if (items.isNotEmpty) {
        orders.add(
          PreOrder(
            id: doc.id,
            reservationId: data['reservationId'] as String? ?? data['bookingId'] as String? ?? doc.id,
            tableId: 't_${data['tableNumber'] ?? 1}',
            tableNumber: (data['tableNumber'] as num?)?.toInt() ?? 1,
            customerName: data['customerName'] as String? ?? 'Customer',
            guests: (data['guests'] as num?)?.toInt() ?? 2,
            reservationTime: _parseDateTime(data['reservationTime'] ?? data['date']),
            items: items,
          ),
        );
      }
    }

    orders.sort((a, b) => b.reservationTime.compareTo(a.reservationTime));
    return orders;
  }

  @override
  Stream<List<PreOrder>> watchPreOrders() async* {
    final currentUser = auth.currentUser;
    final partnerUid = currentUser?.uid ?? '';
    String partnerName = '';

    if (partnerUid.isNotEmpty) {
      try {
        final doc = await firestore.collection('restaurants').doc(partnerUid).get();
        partnerName = doc.data()?['name'] as String? ?? '';
      } catch (_) {}
    }

    // Stream both pre_orders and bookings collections
    final preOrdersStream = firestore.collection('pre_orders').snapshots();
    final bookingsStream = firestore.collection('bookings').snapshots();

    await for (final preSnap in preOrdersStream) {
      final bookSnap = await firestore.collection('bookings').get();
      final allDocs = [...preSnap.docs, ...bookSnap.docs];
      yield _mapSnapshotToPreOrders(allDocs, partnerUid, partnerName);
    }
  }

  @override
  Future<List<PreOrder>> getPreOrders() async {
    final currentUser = auth.currentUser;
    final partnerUid = currentUser?.uid ?? '';
    String partnerName = '';

    if (partnerUid.isNotEmpty) {
      try {
        final doc = await firestore.collection('restaurants').doc(partnerUid).get();
        partnerName = doc.data()?['name'] as String? ?? '';
      } catch (_) {}
    }

    final preSnap = await firestore.collection('pre_orders').get();
    final bookSnap = await firestore.collection('bookings').get();
    final allDocs = [...preSnap.docs, ...bookSnap.docs];

    return _mapSnapshotToPreOrders(allDocs, partnerUid, partnerName);
  }
}
