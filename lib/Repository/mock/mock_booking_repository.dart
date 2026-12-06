import 'dart:async';
import '../../model/partner/booking_models.dart';
import '../../view/Authenciation/Partner/tables/table_models.dart';
import '../booking_repository.dart';

/// Mock implementation of BookingRepository for Cloud Cafe.
class MockBookingRepository implements BookingRepository {
  final List<Booking> _bookings = [];
  final StreamController<List<Booking>> _controller =
      StreamController<List<Booking>>.broadcast();

  final RestaurantPolicy _policy = const RestaurantPolicy(
    depositAmount: 1000,
    cancellationDeadlineHours: 2,
    graceMinutes: 15,
  );

  MockBookingRepository() {
    _seedBookings();
  }

  @override
  RestaurantPolicy getPolicy() => _policy;

  void _seedBookings() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final yesterday = today.subtract(const Duration(days: 1));

    _bookings.addAll([
      // --- TODAY'S BOOKINGS ---
      // 1. Confirmed today (upcoming in 1 hour) with pre-order
      Booking(
        id: 'BK-1029',
        customerName: 'Aayush Shrestha',
        phone: '9801234567',
        email: 'aayush.shrestha@gmail.com',
        guests: 4,
        tableId: 'tbl_3',
        tableName: 'Table 3',
        sectionName: 'Indoor',
        date: today,
        arrivalTimeStr: '7:30 PM',
        arrivalHour: 19,
        arrivalMinute: 30,
        durationMinutes: 90,
        status: BookingStatus.confirmed,
        paymentStatus: PaymentStatus.successful,
        depositAmount: 1000,
        paymentReference: 'ESW-8891023',
        specialRequests: 'Window seat if available. Celebrating birthday.',
        hasPreOrder: true,
        preOrderSummary: '2x Woodfired Pizza, 2x Cappuccino - Rs. 1,940 - Paid',
        createdAt: now.subtract(const Duration(hours: 3)),
        history: [
          BookingEvent(
            time: now.subtract(const Duration(hours: 3)),
            text: 'Booking created by customer via app',
            actor: 'Customer',
          ),
          BookingEvent(
            time: now.subtract(const Duration(hours: 2, minutes: 55)),
            text: 'Deposit of Rs. 1,000 paid via eSewa',
            actor: 'System',
          ),
        ],
      ),

      // 2. Confirmed today (Ready to Check-in or Mark No-Show)
      Booking(
        id: 'BK-1025',
        customerName: 'Sita Gurung',
        phone: '9808765432',
        email: 'sita.gurung@yahoo.com',
        guests: 4,
        tableId: 'tbl_4',
        tableName: 'Table 4',
        sectionName: 'Indoor',
        date: today,
        arrivalTimeStr: '7:00 PM',
        arrivalHour: 19,
        arrivalMinute: 0,
        durationMinutes: 90,
        status: BookingStatus.confirmed,
        paymentStatus: PaymentStatus.successful,
        depositAmount: 1000,
        paymentReference: 'ESW-110293',
        specialRequests: 'High chair for infant required.',
        createdAt: now.subtract(const Duration(hours: 4)),
        history: [
          BookingEvent(
            time: now.subtract(const Duration(hours: 4)),
            text: 'Booking confirmed with deposit',
            actor: 'Customer',
          ),
        ],
      ),

      // 3. Arrived today (Seated)
      Booking(
        id: 'BK-1021',
        customerName: 'Anish Thapa',
        phone: '9845678901',
        email: 'anish.thapa@outlook.com',
        guests: 2,
        tableId: 'tbl_5',
        tableName: 'Table 5',
        sectionName: 'Indoor',
        date: today,
        arrivalTimeStr: '6:30 PM',
        arrivalHour: 18,
        arrivalMinute: 30,
        durationMinutes: 90,
        status: BookingStatus.arrived,
        paymentStatus: PaymentStatus.successful,
        depositAmount: 1000,
        paymentReference: 'KHL-998120',
        hasPreOrder: true,
        preOrderSummary: '2x Chicken Momo, 2x Iced Latte - Rs. 1,140 - Paid',
        createdAt: now.subtract(const Duration(hours: 5)),
        history: [
          BookingEvent(
            time: now.subtract(const Duration(hours: 5)),
            text: 'Booking created with deposit',
            actor: 'Customer',
          ),
          BookingEvent(
            time: now.subtract(const Duration(minutes: 40)),
            text: 'Checked in by Receptionist (Table 5 occupied)',
            actor: 'Receptionist',
          ),
        ],
      ),

      // 4. Awaiting Payment today (Active 10-minute hold)
      Booking(
        id: 'BK-1030',
        customerName: 'Bishal Nepal',
        phone: '9841234567',
        email: 'bishal.nepal@gmail.com',
        guests: 2,
        tableId: 'tbl_1',
        tableName: 'Table 1',
        sectionName: 'Indoor',
        date: today,
        arrivalTimeStr: '8:00 PM',
        arrivalHour: 20,
        arrivalMinute: 0,
        durationMinutes: 90,
        status: BookingStatus.awaitingPayment,
        paymentStatus: PaymentStatus.pending,
        depositAmount: 1000,
        createdAt: now.subtract(const Duration(minutes: 4)),
        holdExpiresAt: now.add(const Duration(minutes: 6)),
        history: [
          BookingEvent(
            time: now.subtract(const Duration(minutes: 4)),
            text: 'Hold initiated (10 minutes deposit hold)',
            actor: 'Customer',
          ),
        ],
      ),

      // 5. Confirmed today later evening
      Booking(
        id: 'BK-1033',
        customerName: 'Pooja Sharma',
        phone: '9812345678',
        email: 'pooja.s@gmail.com',
        guests: 6,
        tableId: 'tbl_8',
        tableName: 'Table 8',
        sectionName: 'Outdoor',
        date: today,
        arrivalTimeStr: '8:30 PM',
        arrivalHour: 20,
        arrivalMinute: 30,
        durationMinutes: 90,
        status: BookingStatus.confirmed,
        paymentStatus: PaymentStatus.successful,
        depositAmount: 1000,
        paymentReference: 'ESW-554109',
        specialRequests: 'Quiet outdoor table preference.',
        createdAt: now.subtract(const Duration(hours: 2)),
        history: [
          BookingEvent(
            time: now.subtract(const Duration(hours: 2)),
            text: 'Booking confirmed with deposit',
            actor: 'Customer',
          ),
        ],
      ),

      // --- TOMORROW & UPCOMING ---
      // 6. Confirmed Tomorrow lunch
      Booking(
        id: 'BK-1040',
        customerName: 'Rohan Karki',
        phone: '9860123456',
        email: 'rohan.karki@gmail.com',
        guests: 3,
        tableId: 'tbl_2',
        tableName: 'Table 2',
        sectionName: 'Indoor',
        date: tomorrow,
        arrivalTimeStr: '5:30 PM',
        arrivalHour: 17,
        arrivalMinute: 30,
        durationMinutes: 90,
        status: BookingStatus.confirmed,
        paymentStatus: PaymentStatus.successful,
        depositAmount: 1000,
        paymentReference: 'ESW-776102',
        createdAt: now.subtract(const Duration(hours: 6)),
        history: [
          BookingEvent(
            time: now.subtract(const Duration(hours: 6)),
            text: 'Booking created with deposit',
            actor: 'Customer',
          ),
        ],
      ),

      // 7. Confirmed Tomorrow dinner
      Booking(
        id: 'BK-1042',
        customerName: 'Kiran Adhikari',
        phone: '9811223344',
        email: 'kiran.a@gmail.com',
        guests: 4,
        tableId: 'tbl_7',
        tableName: 'Table 7',
        sectionName: 'Outdoor',
        date: tomorrow,
        arrivalTimeStr: '7:30 PM',
        arrivalHour: 19,
        arrivalMinute: 30,
        durationMinutes: 90,
        status: BookingStatus.confirmed,
        paymentStatus: PaymentStatus.successful,
        depositAmount: 1000,
        paymentReference: 'KHL-882019',
        hasPreOrder: true,
        preOrderSummary: '3x Organic Breakfast Bowl - Rs. 1,650 - Paid',
        createdAt: now.subtract(const Duration(hours: 8)),
        history: [
          BookingEvent(
            time: now.subtract(const Duration(hours: 8)),
            text: 'Booking confirmed with deposit',
            actor: 'Customer',
          ),
        ],
      ),

      // 8. Confirmed Rooftop Tomorrow
      Booking(
        id: 'BK-1045',
        customerName: 'Sweta Joshi',
        phone: '9866554433',
        email: 'sweta.j@gmail.com',
        guests: 6,
        tableId: 'tbl_12',
        tableName: 'Table 12',
        sectionName: 'Rooftop',
        date: tomorrow,
        arrivalTimeStr: '8:00 PM',
        arrivalHour: 20,
        arrivalMinute: 0,
        durationMinutes: 90,
        status: BookingStatus.confirmed,
        paymentStatus: PaymentStatus.successful,
        depositAmount: 1000,
        paymentReference: 'ESW-900213',
        createdAt: now.subtract(const Duration(hours: 10)),
        history: [
          BookingEvent(
            time: now.subtract(const Duration(hours: 10)),
            text: 'Booking confirmed with deposit',
            actor: 'Customer',
          ),
        ],
      ),

      // --- PAST / COMPLETED / CANCELLED / NO-SHOW ---
      // 9. Completed Yesterday
      Booking(
        id: 'BK-1002',
        customerName: 'Pradeep Maharjan',
        phone: '9800112233',
        email: 'pradeep.m@gmail.com',
        guests: 4,
        tableId: 'tbl_10',
        tableName: 'Table 10',
        sectionName: 'Outdoor',
        date: yesterday,
        arrivalTimeStr: '6:00 PM',
        arrivalHour: 18,
        arrivalMinute: 0,
        durationMinutes: 90,
        status: BookingStatus.completed,
        paymentStatus: PaymentStatus.successful,
        depositAmount: 1000,
        createdAt: yesterday.subtract(const Duration(hours: 5)),
        history: [
          BookingEvent(
            time: yesterday,
            text: 'Order and booking completed',
            actor: 'System',
          ),
        ],
      ),

      // 10. Cancelled Yesterday by customer
      Booking(
        id: 'BK-0995',
        customerName: 'Salina Tamang',
        phone: '9849988776',
        email: 'salina.t@gmail.com',
        guests: 2,
        tableId: 'tbl_9',
        tableName: 'Table 9',
        sectionName: 'Outdoor',
        date: yesterday,
        arrivalTimeStr: '7:30 PM',
        arrivalHour: 19,
        arrivalMinute: 30,
        durationMinutes: 90,
        status: BookingStatus.cancelled,
        paymentStatus: PaymentStatus.refunded,
        depositAmount: 1000,
        cancelReason: 'Customer requested cancellation before 2-hour deadline',
        createdAt: yesterday.subtract(const Duration(hours: 10)),
        history: [
          BookingEvent(
            time: yesterday.subtract(const Duration(hours: 4)),
            text: 'Cancelled by customer (Full Rs. 1,000 refund processed)',
            actor: 'Customer',
          ),
        ],
      ),

      // 11. No-Show Yesterday
      Booking(
        id: 'BK-0988',
        customerName: 'Mani Raj',
        phone: '9811998877',
        email: 'mani.raj@gmail.com',
        guests: 2,
        tableId: 'tbl_11',
        tableName: 'Table 11',
        sectionName: 'Rooftop',
        date: yesterday,
        arrivalTimeStr: '8:00 PM',
        arrivalHour: 20,
        arrivalMinute: 0,
        durationMinutes: 90,
        status: BookingStatus.noShow,
        paymentStatus: PaymentStatus.successful,
        depositAmount: 1000,
        createdAt: yesterday.subtract(const Duration(hours: 12)),
        history: [
          BookingEvent(
            time: yesterday.add(const Duration(minutes: 30)),
            text: 'Marked No-Show by Receptionist (Deposit non-refundable)',
            actor: 'Receptionist',
          ),
        ],
      ),

      // 12. Cancelled Today by Partner (Table maintenance)
      Booking(
        id: 'BK-1012',
        customerName: 'Yagya Prasad',
        phone: '9803344556',
        email: 'yagya.p@gmail.com',
        guests: 3,
        tableId: 'tbl_6',
        tableName: 'Table 6',
        sectionName: 'Indoor',
        date: today,
        arrivalTimeStr: '5:00 PM',
        arrivalHour: 17,
        arrivalMinute: 0,
        durationMinutes: 90,
        status: BookingStatus.cancelled,
        paymentStatus: PaymentStatus.refunded,
        depositAmount: 1000,
        cancelReason: 'Table unavailable due to indoor maintenance',
        createdAt: today.subtract(const Duration(hours: 8)),
        history: [
          BookingEvent(
            time: today.subtract(const Duration(hours: 2)),
            text: 'Cancelled by Partner (Full Rs. 1,000 refund issued)',
            actor: 'Partner',
          ),
        ],
      ),
    ]);
  }

  void _notifyListeners() {
    if (!_controller.isClosed) {
      _controller.add(List.unmodifiable(_bookings));
    }
  }

  @override
  Stream<List<Booking>> watchBookings() {
    Future.microtask(() => _notifyListeners());
    return _controller.stream;
  }

  @override
  Future<List<Booking>> getBookings() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List.unmodifiable(_bookings);
  }

  @override
  Future<Booking> getBooking(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _bookings.firstWhere(
      (b) => b.id == id,
      orElse: () => throw Exception('Booking not found: $id'),
    );
  }

  @override
  Future<Booking> checkIn(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final idx = _bookings.indexWhere((b) => b.id == id);
    if (idx == -1) throw Exception('Booking $id not found');

    final booking = _bookings[idx];
    if (!booking.canCheckIn()) {
      throw StateError('Only confirmed bookings can be checked in.');
    }

    final now = DateTime.now();
    final updatedHistory = List<BookingEvent>.from(booking.history)
      ..add(BookingEvent(
        time: now,
        text: 'Checked in at ${now.hour % 12 == 0 ? 12 : now.hour % 12}:${now.minute.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'} (Table ${booking.tableName} Occupied)',
        actor: 'Receptionist',
      ));

    final updated = booking.copyWith(
      status: BookingStatus.arrived,
      history: updatedHistory,
    );

    _bookings[idx] = updated;

    // Minimal integration with Tables module: set table status to Occupied
    TableRepository.instance.setStatus(booking.tableId, TableStatus.occupied);

    _notifyListeners();
    return updated;
  }

  @override
  Future<Booking> markNoShow(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final idx = _bookings.indexWhere((b) => b.id == id);
    if (idx == -1) throw Exception('Booking $id not found');

    final booking = _bookings[idx];
    if (!booking.canMarkNoShow(graceMinutes: _policy.graceMinutes)) {
      throw StateError(
          'Cannot mark no-show before arrival time + ${_policy.graceMinutes} minutes grace period (${booking.noShowAvailableTimeStr()}).');
    }

    final now = DateTime.now();
    final updatedHistory = List<BookingEvent>.from(booking.history)
      ..add(BookingEvent(
        time: now,
        text: 'Marked No-Show (Deposit non-refundable per policy)',
        actor: 'Receptionist',
      ));

    final updated = booking.copyWith(
      status: BookingStatus.noShow,
      history: updatedHistory,
    );

    _bookings[idx] = updated;

    // Free up table
    TableRepository.instance.setStatus(booking.tableId, TableStatus.available);

    _notifyListeners();
    return updated;
  }

  @override
  Future<Booking> cancelBooking(
      String id, String reason, bool byPartner) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final idx = _bookings.indexWhere((b) => b.id == id);
    if (idx == -1) throw Exception('Booking $id not found');

    final booking = _bookings[idx];
    if (booking.status != BookingStatus.confirmed &&
        booking.status != BookingStatus.awaitingPayment) {
      throw StateError('Only confirmed or awaiting payment bookings can be cancelled.');
    }

    final now = DateTime.now();

    // Check cancellation deadline (2 hours before arrival)
    final hoursUntilArrival =
        booking.fullArrivalDateTime.difference(now).inHours;
    final isRefunded = byPartner ||
        hoursUntilArrival >= _policy.cancellationDeadlineHours ||
        booking.paymentStatus == PaymentStatus.successful;

    final refundText = isRefunded
        ? 'Full deposit refund of Rs. ${booking.depositAmount} processed.'
        : 'Deposit non-refundable (cancelled within ${_policy.cancellationDeadlineHours}h deadline).';

    final updatedHistory = List<BookingEvent>.from(booking.history)
      ..add(BookingEvent(
        time: now,
        text: 'Cancelled by ${byPartner ? "Partner" : "Customer"}: $reason. $refundText',
        actor: byPartner ? 'Partner' : 'Customer',
      ));

    final updated = booking.copyWith(
      status: BookingStatus.cancelled,
      paymentStatus: isRefunded ? PaymentStatus.refunded : booking.paymentStatus,
      cancelReason: reason,
      history: updatedHistory,
    );

    _bookings[idx] = updated;

    // Free up table
    TableRepository.instance.setStatus(booking.tableId, TableStatus.available);

    _notifyListeners();
    return updated;
  }

  @override
  Future<Booking> completeBooking(String id) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final idx = _bookings.indexWhere((b) => b.id == id);
    if (idx == -1) throw Exception('Booking $id not found');

    final booking = _bookings[idx];
    if (booking.status != BookingStatus.arrived) {
      throw StateError('Only seated / arrived bookings can be completed.');
    }

    final now = DateTime.now();
    final updatedHistory = List<BookingEvent>.from(booking.history)
      ..add(BookingEvent(
        time: now,
        text: 'Booking completed (Table set to Cleaning)',
        actor: 'Receptionist',
      ));

    final updated = booking.copyWith(
      status: BookingStatus.completed,
      history: updatedHistory,
    );

    _bookings[idx] = updated;

    // Set table status to Cleaning
    TableRepository.instance.setStatus(booking.tableId, TableStatus.cleaning);

    _notifyListeners();
    return updated;
  }

  // TODO: Replace in-memory mock repository methods with ApiBookingRepository for Flask REST API.
}
