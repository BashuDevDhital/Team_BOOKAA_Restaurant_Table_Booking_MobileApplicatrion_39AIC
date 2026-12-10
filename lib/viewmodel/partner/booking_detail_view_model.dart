import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../model/partner/booking_models.dart';
import '../../Repository/partner/booking_repository.dart';
import 'orders_view_model.dart';

/// ViewModel for Booking Detail screen managing check-in, no-show, and cancellation policies.
class BookingDetailViewModel extends ChangeNotifier {
  final BookingRepository repository;
  final String bookingId;

  StreamSubscription<List<Booking>>? _subscription;

  ViewState _state = ViewState.loading;
  ViewState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Booking? _booking;
  Booking? get booking => _booking;

  BookingDetailViewModel({
    required this.repository,
    required this.bookingId,
  }) {
    _loadBooking();
  }

  void _loadBooking() {
    _state = ViewState.loading;
    notifyListeners();

    _subscription = repository.watchBookings().listen(
      (bookings) {
        try {
          _booking = bookings.firstWhere((b) => b.id == bookingId);
          _state = ViewState.success;
          _errorMessage = null;
        } catch (_) {
          _state = ViewState.error;
          _errorMessage = 'Booking $bookingId not found';
        }
        notifyListeners();
      },
      onError: (err) {
        _state = ViewState.error;
        _errorMessage = err.toString();
        notifyListeners();
      },
    );
  }

  RestaurantPolicy get policy => repository.getPolicy();

  String computeCancellationRefundEstimate(bool byPartner) {
    if (_booking == null) return '';
    if (byPartner) {
      return 'Deposit of Rs. ${_booking!.depositAmount} will be fully refunded to the guest.';
    }

    final now = DateTime.now();
    final hoursUntilArrival =
        _booking!.fullArrivalDateTime.difference(now).inHours;

    if (hoursUntilArrival >= policy.cancellationDeadlineHours) {
      return 'Deposit of Rs. ${_booking!.depositAmount} will be fully refunded (cancelled before ${policy.cancellationDeadlineHours}-hour deadline).';
    } else {
      return 'Deposit of Rs. ${_booking!.depositAmount} is non-refundable under policy (cancelled within ${policy.cancellationDeadlineHours} hours of arrival).';
    }
  }

  Future<bool> checkIn() async {
    if (_booking == null || !_booking!.canCheckIn()) return false;
    return _performAction(() => repository.checkIn(bookingId));
  }

  Future<bool> markNoShow() async {
    if (_booking == null) return false;
    return _performAction(() => repository.markNoShow(bookingId));
  }

  Future<bool> cancelBooking(String reason, {bool byPartner = true}) async {
    if (_booking == null) return false;
    return _performAction(
        () => repository.cancelBooking(bookingId, reason, byPartner));
  }

  Future<bool> completeBooking() async {
    if (_booking == null) return false;
    return _performAction(() => repository.completeBooking(bookingId));
  }

  Future<bool> _performAction(Future<Booking> Function() action) async {
    try {
      _state = ViewState.loading;
      notifyListeners();
      final updated = await action();
      _booking = updated;
      _state = ViewState.success;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _state = ViewState.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
