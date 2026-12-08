import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../model/partner/queue_models.dart';
import '../../Repository/partner/queue_repository.dart';
import 'orders_view_model.dart';

/// ViewModel managing queue state, estimated wait times, and exception actions.
class QueueViewModel extends ChangeNotifier {
  final QueueRepository repository;

  StreamSubscription<List<QueueEntry>>? _queueSub;
  StreamSubscription<QueueSettings>? _settingsSub;

  ViewState _state = ViewState.loading;
  ViewState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<QueueEntry> _allEntries = [];
  QueueSettings _settings = const QueueSettings();
  QueueSettings get settings => _settings;

  QueueViewModel({required this.repository}) {
    _initSubscriptions();
  }

  void _initSubscriptions() {
    _state = ViewState.loading;
    notifyListeners();

    _queueSub = repository.watchQueue().listen(
      (entries) {
        _allEntries = entries;
        _state = ViewState.success;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (err) {
        _state = ViewState.error;
        _errorMessage = err.toString();
        notifyListeners();
      },
    );

    _settingsSub = repository.watchSettings().listen((st) {
      _settings = st;
      notifyListeners();
    });
  }

  // Active waiting or offered entries ordered by position
  List<QueueEntry> get activeQueue {
    final active = _allEntries
        .where((e) =>
            e.status == QueueStatus.waiting || e.status == QueueStatus.offered)
        .toList();
    active.sort((a, b) => a.joinedAt.compareTo(b.joinedAt));
    return active;
  }

  int get waitingCount =>
      _allEntries.where((e) => e.status == QueueStatus.waiting).length;

  int get offeredCount =>
      _allEntries.where((e) => e.status == QueueStatus.offered).length;

  /// Estimate wait time based on position index (approx 4 mins per waiting party ahead)
  int computeEstimatedWaitMinutes(QueueEntry entry) {
    final activeList = activeQueue;
    final pos = activeList.indexWhere((e) => e.id == entry.id);
    if (pos <= 0) return 3; // First in line
    return (pos * 4) + 3;
  }

  Future<bool> pauseResumeQueue(bool isPaused) async {
    try {
      await repository.pauseResumeQueue(isPaused);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateOfferTimeLimit(int minutes) async {
    try {
      await repository.updateOfferTimeLimit(minutes);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeEntry(String id, String reason) async {
    try {
      await repository.removeEntry(id, reason);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> offerTableToEntry(String id, String tableName) async {
    try {
      await repository.offerTableToEntry(id, tableName);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> simulateTableFreed() async {
    await repository.simulateTableFreed();
  }

  @override
  void dispose() {
    _queueSub?.cancel();
    _settingsSub?.cancel();
    super.dispose();
  }
}
