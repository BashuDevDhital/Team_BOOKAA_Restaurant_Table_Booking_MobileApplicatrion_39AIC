import '../../model/partner/queue_models.dart';

/// Abstract interface for Queue Repository.
abstract class QueueRepository {
  /// Stream of live queue entries.
  Stream<List<QueueEntry>> watchQueue();

  /// Stream of queue settings (paused state, offer time limit).
  Stream<QueueSettings> watchSettings();

  /// Current queue settings.
  QueueSettings get settings;

  /// Add new walk-in / app party to waiting queue.
  Future<void> joinWalkIn(QueueEntry entry);

  /// Remove entry from queue with reason.
  Future<void> removeEntry(String id, String reason);

  /// Manually offer specific table to entry.
  Future<void> offerTableToEntry(String id, String tableName);

  /// Toggle pause/resume on queue.
  Future<void> pauseResumeQueue(bool isPaused);

  /// Update offer time limit minutes (3 / 5 / 10 min).
  Future<void> updateOfferTimeLimit(int minutes);

  /// Debug automation trigger: simulate table freed.
  Future<void> simulateTableFreed();
}
