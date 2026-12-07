import 'dart:async';
import '../../model/partner/queue_models.dart';
import '../queue_repository.dart';

/// Mock implementation of QueueRepository with in-memory state & automated offer simulation.
class MockQueueRepository implements QueueRepository {
  final List<QueueEntry> _entries = [];
  QueueSettings _settings = const QueueSettings(
    offerTimeLimitMinutes: 5,
    isPaused: false,
  );

  final StreamController<List<QueueEntry>> _queueController =
      StreamController<List<QueueEntry>>.broadcast();
  final StreamController<QueueSettings> _settingsController =
      StreamController<QueueSettings>.broadcast();

  MockQueueRepository() {
    _seedEntries();
  }

  @override
  QueueSettings get settings => _settings;

  void _seedEntries() {
    final now = DateTime.now();

    _entries.addAll([
      QueueEntry(
        id: 'QE-101',
        customerName: 'Aashish Gurung',
        phone: '9801122334',
        partySize: 2,
        preferredSection: 'Indoor',
        joinedAt: now.subtract(const Duration(minutes: 18)),
        status: QueueStatus.offered,
        offeredTableName: 'Table 1',
        offerExpiresAt: now.add(const Duration(minutes: 3)),
        source: QueueSource.walkIn,
      ),
      QueueEntry(
        id: 'QE-102',
        customerName: 'Priyanka Karki',
        phone: '9841122334',
        partySize: 4,
        preferredSection: 'Rooftop',
        joinedAt: now.subtract(const Duration(minutes: 14)),
        status: QueueStatus.waiting,
        source: QueueSource.app,
      ),
      QueueEntry(
        id: 'QE-103',
        customerName: 'Suman Maharjan',
        phone: '9811223344',
        partySize: 2,
        preferredSection: 'Outdoor',
        joinedAt: now.subtract(const Duration(minutes: 10)),
        status: QueueStatus.waiting,
        source: QueueSource.walkIn,
      ),
      QueueEntry(
        id: 'QE-104',
        customerName: 'Dikshya Rayamajhi',
        phone: '9866112233',
        partySize: 6,
        preferredSection: 'Indoor',
        joinedAt: now.subtract(const Duration(minutes: 6)),
        status: QueueStatus.waiting,
        source: QueueSource.app,
      ),
      QueueEntry(
        id: 'QE-105',
        customerName: 'Nabin Bhattarai',
        phone: '9808112233',
        partySize: 3,
        preferredSection: 'Rooftop',
        joinedAt: now.subtract(const Duration(minutes: 2)),
        status: QueueStatus.waiting,
        source: QueueSource.walkIn,
      ),
      QueueEntry(
        id: 'QE-106',
        customerName: 'Sarita Sharma',
        phone: '9849112233',
        partySize: 2,
        joinedAt: now.subtract(const Duration(minutes: 1)),
        status: QueueStatus.waiting,
        source: QueueSource.app,
      ),
    ]);
  }

  void _notifyQueue() {
    if (!_queueController.isClosed) {
      _queueController.add(List.unmodifiable(_entries));
    }
  }

  void _notifySettings() {
    if (!_settingsController.isClosed) {
      _settingsController.add(_settings);
    }
  }

  @override
  Stream<List<QueueEntry>> watchQueue() {
    Future.microtask(() => _notifyQueue());
    return _queueController.stream;
  }

  @override
  Stream<QueueSettings> watchSettings() {
    Future.microtask(() => _notifySettings());
    return _settingsController.stream;
  }

  @override
  Future<void> joinWalkIn(QueueEntry entry) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _entries.add(entry);
    _notifyQueue();
  }

  @override
  Future<void> removeEntry(String id, String reason) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final idx = _entries.indexWhere((e) => e.id == id);
    if (idx != -1) {
      _entries[idx] = _entries[idx].copyWith(
        status: QueueStatus.left,
        removeReason: reason,
      );
      _notifyQueue();
    }
  }

  @override
  Future<void> offerTableToEntry(String id, String tableName) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final idx = _entries.indexWhere((e) => e.id == id);
    if (idx != -1) {
      final now = DateTime.now();
      _entries[idx] = _entries[idx].copyWith(
        status: QueueStatus.offered,
        offeredTableName: tableName,
        offerExpiresAt:
            now.add(Duration(minutes: _settings.offerTimeLimitMinutes)),
      );
      _notifyQueue();
    }
  }

  @override
  Future<void> pauseResumeQueue(bool isPaused) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _settings = _settings.copyWith(isPaused: isPaused);
    _notifySettings();
  }

  @override
  Future<void> updateOfferTimeLimit(int minutes) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _settings = _settings.copyWith(offerTimeLimitMinutes: minutes);
    _notifySettings();
  }

  @override
  Future<void> simulateTableFreed() async {
    await Future.delayed(const Duration(milliseconds: 400));
    // Find first waiting entry and offer Table 2
    final waitingIdx = _entries.indexWhere((e) => e.status == QueueStatus.waiting);
    if (waitingIdx != -1) {
      final now = DateTime.now();
      _entries[waitingIdx] = _entries[waitingIdx].copyWith(
        status: QueueStatus.offered,
        offeredTableName: 'Table 2',
        offerExpiresAt:
            now.add(Duration(minutes: _settings.offerTimeLimitMinutes)),
      );
      _notifyQueue();
    }
  }

  // TODO: Replace mock queue repository implementation with ApiQueueRepository for Flask REST API.
}
