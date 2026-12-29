import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../dashboard/booking_confirmed_screen.dart';
import 'pre_order_food_sheet.dart';

class _C {
  static const cream = Color(0xFFFFFAF3);
  static const ink = Color(0xFF1B1B1F);
  static const muted = Color(0xFF6B6B76);
  static const accent = Color(0xFFC2410C);
  static const border = Color(0xFFE9E3D8);
  static const summaryBg = Color(0xFFFFF1E0);
}

class RealTableItem {
  final String id;
  final int number;
  final int seats;

  const RealTableItem({
    required this.id,
    required this.number,
    required this.seats,
  });

  factory RealTableItem.fromMap(Map<String, dynamic> map, String docId) {
    return RealTableItem(
      id: docId,
      number: (map['number'] as num?)?.toInt() ?? 1,
      seats: (map['seats'] as num?)?.toInt() ?? 4,
    );
  }
}

class BookTableScreen extends StatefulWidget {
  final String restaurantId;
  final String restaurant;
  final String subtitle;
  final String imageAsset;
  final List<String> photos;

  const BookTableScreen({
    super.key,
    this.restaurantId = '',
    this.restaurant = 'Thapa Restaurant',
    this.subtitle = 'Nepali · Thamel, Kathmandu',
    this.imageAsset = 'assets/images/img_5.png',
    this.photos = const [],
  });

  @override
  State<BookTableScreen> createState() => _BookTableScreenState();
}

class _BookTableScreenState extends State<BookTableScreen> {
  static const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];
  static const _times = [
    '6:00 PM', '6:30 PM', '7:00 PM', '7:30 PM', '8:00 PM', '8:30 PM'
  ];

  late final PageController _pageController;
  int _photoIndex = 0;
  Timer? _autoSlideTimer;

  late final List<DateTime> _dates;
  int _dateIndex = 0;
  int _guests = 2;
  int _timeIndex = 2;
  int _selectedTableIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _startAutoSlide();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _dates = List.generate(5, (i) => today.add(Duration(days: i)));
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!_pageController.hasClients) return;
      final displayPhotos = _getPhotosList();
      if (displayPhotos.isEmpty) return;
      final next = (_photoIndex + 1) % displayPhotos.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  List<String> _getPhotosList() {
    if (widget.photos.isNotEmpty) return widget.photos;
    if (widget.imageAsset.isNotEmpty) return [widget.imageAsset];
    return ['assets/images/img_5.png'];
  }

  DateTime get _selectedDate => _dates[_dateIndex];

  String _buildSummary(RealTableItem? table) {
    final d = _selectedDate;
    final month = _monthNames[d.month - 1].substring(0, 3);
    final guestsStr = _guests == 1 ? '1 guest' : '$_guests guests';
    final tableStr = table != null ? 'Table #${table.number} (${table.seats} Seats)' : 'Table Booking';
    return '$tableStr · ${_dayNames[d.weekday - 1]}, ${d.day} $month · ${_times[_timeIndex]} · $guestsStr';
  }

  void _openPreOrderSheet(RealTableItem? selectedTable) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => PreOrderFoodSheet(
        restaurantId: widget.restaurantId,
        restaurantName: widget.restaurant,
        onConfirmBooking: (selectedPreOrders, totalAmount) {
          _confirmBooking(selectedTable, selectedPreOrders, totalAmount);
        },
      ),
    );
  }

  Future<void> _confirmBooking(
    RealTableItem? selectedTable,
    List<Map<String, dynamic>> preOrders,
    double preOrderTotal,
  ) async {
    final bookingId = 'BK-${1000 + DateTime.now().millisecondsSinceEpoch % 9000}';
    final displayPhotos = _getPhotosList();
    final photo = displayPhotos.first;
    final user = FirebaseAuth.instance.currentUser;

    String customerName = user?.displayName ?? 'Customer';
    String customerEmail = user?.email ?? '';
    String customerContact = '';

    if (user != null) {
      try {
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (userDoc.exists && userDoc.data() != null) {
          final data = userDoc.data()!;
          if (data['name'] != null && (data['name'] as String).trim().isNotEmpty) {
            customerName = (data['name'] as String).trim();
          }
          if (data['contact'] != null && (data['contact'] as String).trim().isNotEmpty) {
            customerContact = (data['contact'] as String).trim();
          }
          if (data['email'] != null && (data['email'] as String).trim().isNotEmpty) {
            customerEmail = (data['email'] as String).trim();
          }
        }
      } catch (_) {}
    }

    try {
      await FirebaseFirestore.instance.collection('bookings').add({
        'bookingId': bookingId,
        'userId': user?.uid ?? '',
        'customerName': customerName,
        'customerEmail': customerEmail,
        'customerContact': customerContact,
        'restaurantId': widget.restaurantId,
        'restaurantName': widget.restaurant,
        'tableNumber': selectedTable?.number ?? 1,
        'tableSeats': selectedTable?.seats ?? 4,
        'date': _selectedDate.toIso8601String(),
        'time': _times[_timeIndex],
        'guests': _guests,
        'status': 'Confirmed',
        'hasPreOrder': preOrders.isNotEmpty,
        'preOrderItems': preOrders,
        'preOrderTotal': preOrderTotal,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (preOrders.isNotEmpty) {
        await FirebaseFirestore.instance.collection('pre_orders').add({
          'reservationId': bookingId,
          'restaurantId': widget.restaurantId,
          'restaurantName': widget.restaurant,
          'tableNumber': selectedTable?.number ?? 1,
          'customerName': customerName,
          'customerContact': customerContact,
          'guests': _guests,
          'reservationTime': _selectedDate.toIso8601String(),
          'items': preOrders,
          'totalAmount': preOrderTotal,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (_) {}

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BookingConfirmedScreen(
          restaurant: widget.restaurant,
          address: widget.subtitle,
          imageAsset: photo,
          date: _selectedDate,
          time: _times[_timeIndex],
          guests: _guests,
          bookingId: bookingId,
        ),
      ),
    );
  }

  Widget _buildImage(String imgPath) {
    if (imgPath.startsWith('http://') || imgPath.startsWith('https://')) {
      return Image.network(
        imgPath,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _imageError(),
      );
    }
    final file = File(imgPath);
    if (file.existsSync()) {
      return Image.file(
        file,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _imageError(),
      );
    }
    return Image.asset(
      imgPath,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _imageError(),
    );
  }

  Widget _imageError() {
    return Container(
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: const Icon(Icons.restaurant, color: _C.accent, size: 36),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayPhotos = _getPhotosList();

    return StreamBuilder<QuerySnapshot>(
      stream: widget.restaurantId.isNotEmpty
          ? FirebaseFirestore.instance
              .collection('restaurants')
              .doc(widget.restaurantId)
              .collection('tables')
              .snapshots()
          : FirebaseFirestore.instance.collection('restaurants').where('name', isEqualTo: widget.restaurant).snapshots(),
      builder: (context, snapshot) {
        List<RealTableItem> realTables = [];
        if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
          realTables = snapshot.data!.docs
              .map((doc) => RealTableItem.fromMap(doc.data() as Map<String, dynamic>, doc.id))
              .toList()
            ..sort((a, b) => a.number.compareTo(b.number));
        } else {
          realTables = [const RealTableItem(id: 't1', number: 1, seats: 4)];
        }

        if (_selectedTableIndex >= realTables.length) {
          _selectedTableIndex = 0;
        }

        final currentTable = realTables.isNotEmpty ? realTables[_selectedTableIndex] : null;

        return Scaffold(
          backgroundColor: _C.cream,
          body: SafeArea(
            child: Column(
              children: [
                _header(context),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _photoCarousel(displayPhotos),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _restaurantRow(displayPhotos.first),
                              const SizedBox(height: 24),

                              // --- Real Firebase Table Selection ---
                              _tableSelectionSection(realTables),

                              const SizedBox(height: 24),
                              _dateSection(),
                              const SizedBox(height: 20),
                              _guestsRow(currentTable?.seats ?? 4),
                              const SizedBox(height: 24),
                              _timeSection(),
                              const SizedBox(height: 20),
                              _summaryCard(currentTable),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => _openPreOrderSheet(currentTable),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _C.accent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      child: Text('Proceed to Booking (Table #${currentTable?.number ?? 1})'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.chevron_left, color: _C.ink, size: 28),
          ),
          const Text(
            'Book a table',
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600, color: _C.ink),
          ),
        ],
      ),
    );
  }

  Widget _photoCarousel(List<String> photos) {
    return Column(
      children: [
        SizedBox(
          height: 240,
          child: Listener(
            onPointerDown: (_) => _startAutoSlide(),
            child: PageView.builder(
              controller: _pageController,
              itemCount: photos.length,
              onPageChanged: (i) => setState(() => _photoIndex = i),
              itemBuilder: (context, i) {
                return _buildImage(photos[i]);
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            photos.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _photoIndex == i ? 20 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: _photoIndex == i ? _C.accent : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _restaurantRow(String photo) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 56,
            height: 56,
            child: _buildImage(photo),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.restaurant,
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w600, color: _C.ink),
              ),
              const SizedBox(height: 2),
              Text(
                widget.subtitle,
                style: const TextStyle(fontSize: 13, color: _C.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String text) => Text(
        text,
        style: const TextStyle(
            fontSize: 16, fontWeight: FontWeight.w600, color: _C.ink),
      );

  Widget _tableSelectionSection(List<RealTableItem> tables) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _sectionTitle('Real Tables in Firebase'),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _C.summaryBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${tables.length} Table${tables.length == 1 ? '' : 's'} Created',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _C.accent,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Select real table created by restaurant partner',
          style: TextStyle(fontSize: 12, color: _C.muted),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: tables.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, idx) {
              final isSelected = idx == _selectedTableIndex;
              final t = tables[idx];
              return ChoiceChip(
                label: Text(
                  'Table #${t.number} (${t.seats} Seats)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? Colors.white : _C.ink,
                  ),
                ),
                selected: isSelected,
                selectedColor: _C.accent,
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: isSelected ? _C.accent : _C.border,
                  width: 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onSelected: (selected) {
                  if (selected) {
                    setState(() {
                      _selectedTableIndex = idx;
                      if (_guests > t.seats) {
                        _guests = t.seats;
                      }
                    });
                  }
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _dateSection() {
    final d = _selectedDate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _sectionTitle('Choose a date'),
            Text(
              '${_monthNames[d.month - 1]} ${d.year}',
              style: const TextStyle(fontSize: 12, color: _C.muted),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (int i = 0; i < _dates.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: _dateChip(i)),
            ],
          ],
        ),
      ],
    );
  }

  Widget _dateChip(int i) {
    final d = _dates[i];
    final selected = i == _dateIndex;
    return Material(
      color: selected ? _C.ink : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _dateIndex = i),
        child: Container(
          height: 72,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? _C.ink : _C.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _dayNames[d.weekday - 1],
                style: TextStyle(
                    fontSize: 12,
                    color: selected ? Colors.white70 : _C.muted),
              ),
              const SizedBox(height: 4),
              Text(
                '${d.day}',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : _C.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _guestsRow(int maxCapacity) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _sectionTitle('Guests'),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _C.border),
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Fewer guests',
                onPressed: _guests > 1 ? () => setState(() => _guests--) : null,
                icon: const Icon(Icons.remove, size: 20),
                color: _C.ink,
              ),
              SizedBox(
                width: 28,
                child: Text(
                  '$_guests',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _C.ink),
                ),
              ),
              IconButton(
                tooltip: 'More guests',
                onPressed: _guests < maxCapacity ? () => setState(() => _guests++) : null,
                icon: const Icon(Icons.add, size: 20),
                color: _C.ink,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _timeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Choose a time'),
        const SizedBox(height: 4),
        Text(
          'Available times for $_guests ${_guests == 1 ? 'guest' : 'guests'}',
          style: const TextStyle(fontSize: 12, color: _C.muted),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.5,
          children: [
            for (int i = 0; i < _times.length; i++) _timeChip(i),
          ],
        ),
      ],
    );
  }

  Widget _timeChip(int i) {
    final selected = i == _timeIndex;
    return Material(
      color: selected ? _C.accent : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _timeIndex = i),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? _C.accent : _C.border),
          ),
          child: Text(
            _times[i],
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : _C.ink,
            ),
          ),
        ),
      ),
    );
  }

  Widget _summaryCard(RealTableItem? table) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _C.summaryBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your table',
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: _C.accent),
          ),
          const SizedBox(height: 4),
          Text(
            _buildSummary(table),
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w500, color: _C.ink),
          ),
        ],
      ),
    );
  }
}
