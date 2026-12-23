import 'dart:async';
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

  QueueEntry copyWith({
    int? position,
    QueueStatus? status,
  }) {
    return QueueEntry(
      id: id,
      restaurantName: restaurantName,
      location: location,
      position: position ?? this.position,
      status: status ?? this.status,
    );
  }
}

class QueueService {
  QueueService._();
  static final QueueService instance = QueueService._();

  final ValueNotifier<QueueEntry?> current = ValueNotifier<QueueEntry?>(null);
  Timer? _simulationTimer;

  void joinQueue({
    required String restaurantName,
    required String location,
    int partySize = 2,
    int initialPosition = 5,
  }) {
    _simulationTimer?.cancel();

    current.value = QueueEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      restaurantName: restaurantName,
      location: location,
      position: initialPosition,
      status: QueueStatus.waiting,
    );

    // Efficient periodic countdown simulation (moves up position every 6 seconds)
    _simulationTimer = Timer.periodic(const Duration(seconds: 6), (timer) {
      final entry = current.value;
      if (entry == null || entry.status != QueueStatus.waiting) {
        timer.cancel();
        return;
      }

      if (entry.position > 1) {
        current.value = entry.copyWith(position: entry.position - 1);
      } else {
        // Reached #1 -> Table is ready!
        current.value = entry.copyWith(
          position: 0,
          status: QueueStatus.ready,
        );
        timer.cancel();
      }
    });
  }

  void leaveQueue() {
    _simulationTimer?.cancel();
    current.value = null;
  }
}
