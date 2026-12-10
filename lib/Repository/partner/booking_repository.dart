import '../../model/partner/booking_models.dart';

/// Abstract interface for Booking Repository.
abstract class BookingRepository {
  /// Stream of bookings for real-time live updates.
  Stream<List<Booking>> watchBookings();

  /// Fetches current bookings list.
  Future<List<Booking>> getBookings();

  /// Fetches single booking details by ID.
  Future<Booking> getBooking(String id);

  /// Guest arrives: transition status from confirmed -> arrived/seated.
  Future<Booking> checkIn(String id);

  /// Mark guest as no-show after arrival time + grace minutes.
  Future<Booking> markNoShow(String id);

  /// Cancel booking with reason (by partner or guest request).
  Future<Booking> cancelBooking(String id, String reason, bool byPartner);

  /// Complete booking: transition status from arrived -> completed.
  Future<Booking> completeBooking(String id);

  /// Get current restaurant deposit & cancellation policy.
  RestaurantPolicy getPolicy();
}
