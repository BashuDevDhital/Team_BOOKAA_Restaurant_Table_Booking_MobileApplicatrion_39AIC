import 'package:flutter/foundation.dart';

enum QueueStatus { waiting, ready, cancelled, completed }

class QueueEntry {
  final String id;
  final String restaurantName;
  final String location;
  final int position;
  final QueueStatus status;

  QueueEntry({
    required this.id,
    required this.restaurantName,
    required this.location,
    required this.position,
    required this.status,
  });
}

class QueueService {
  QueueService._();
  static final QueueService instance = QueueService._();

  final ValueNotifier<QueueEntry?> current = ValueNotifier<QueueEntry?>(null);

  void joinQueue({required String restaurantName, required String location, int partySize = 2}) {
    current.value = QueueEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      restaurantName: restaurantName,
      location: location,
      position: 5,
      status: QueueStatus.waiting,
    );
  }

  void leaveQueue() {
    current.value = null;
  }
}
