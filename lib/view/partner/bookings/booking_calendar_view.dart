import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../model/partner/booking_models.dart';
import '../../../viewmodel/partner/bookings_view_model.dart';
import '../../Authenciation/Partner/partner_models.dart';
import '../../Authenciation/Widgets/app_theme.dart';
import 'booking_detail_screen.dart';
import 'booking_widgets.dart';

class BookingCalendarView extends StatelessWidget {
  const BookingCalendarView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BookingsViewModel>();
    final selectedDate = vm.selectedCalendarDate;

    return Column(
      children: [
        // Mode Selector (Day | Week | Month) & Date Controls
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            children: [
              // Segmented Choice: Day | Week | Month
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                child: Row(
                  children: [
                    _calTab(vm, 0, 'Day'),
                    _calTab(vm, 1, 'Week'),
                    _calTab(vm, 2, 'Month'),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Navigation Controls Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left_rounded,
                            color: AppColors.textCharcoal),
                        onPressed: () => vm.navigateCalendarDate(-1),
                      ),
                      Text(
                        vm.calendarMode == 2
                            ? '${_getMonthName(selectedDate.month)} ${selectedDate.year}'
                            : formatDate(selectedDate),
                        style: AppTheme.dmSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textCharcoal,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right_rounded,
                            color: AppColors.textCharcoal),
                        onPressed: () => vm.navigateCalendarDate(1),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: () => vm.jumpToTodayCalendar(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.softCreamCard,
                      foregroundColor: AppColors.burntOrange,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: AppColors.inputBorder),
                      ),
                    ),
                    child: Text(
                      'Today',
                      style: AppTheme.dmSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.burntOrange,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Main Calendar Display Area
        Expanded(
          child: vm.calendarMode == 0
              ? _buildDayView(context, vm, selectedDate)
              : vm.calendarMode == 1
                  ? _buildWeekView(context, vm, selectedDate)
                  : _buildMonthView(context, vm, selectedDate),
        ),
      ],
    );
  }

  Widget _calTab(BookingsViewModel vm, int index, String label) {
    final isSelected = vm.calendarMode == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => vm.setCalendarMode(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.softCreamCard : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: AppTheme.dmSans(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? AppColors.burntOrange : AppColors.mutedGray,
            ),
          ),
        ),
      ),
    );
  }

  // --- DAY TIMELINE VIEW (5:00 PM to 11:00 PM) ---
  Widget _buildDayView(
      BuildContext context, BookingsViewModel vm, DateTime date) {
    final dayBookings = vm.bookingsForDate(date);
    const startHour = 17; // 5:00 PM
    const endHour = 23; // 11:00 PM
    const hourHeight = 64.0;

    final now = DateTime.now();
    final isToday = date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(left: 24, right: 24, bottom: 80),
      child: Stack(
        children: [
          // Time Grid Slots
          Column(
            children: List.generate(endHour - startHour + 1, (index) {
              final h = startHour + index;
              final timeLabel =
                  '${h % 12 == 0 ? 12 : h % 12}:00 ${h >= 12 ? 'PM' : 'AM'}';

              return SizedBox(
                height: hourHeight,
                child: Row(
                  children: [
                    SizedBox(
                      width: 65,
                      child: Text(
                        timeLabel,
                        style: AppTheme.dmSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.mutedGray,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 1,
                        color: AppColors.inputBorder,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),

          // Red "Now" line for today
          if (isToday && now.hour >= startHour && now.hour <= endHour)
            Positioned(
              top: ((now.hour - startHour) + (now.minute / 60.0)) * hourHeight,
              left: 65,
              right: 0,
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.errorRed,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 2,
                      color: AppColors.errorRed,
                    ),
                  ),
                ],
              ),
            ),

          // Booking Blocks
          ...dayBookings.map((b) {
            final startOffsetMinutes =
                ((b.arrivalHour - startHour) * 60) + b.arrivalMinute;
            final topPos = (startOffsetMinutes / 60.0) * hourHeight;
            final blockHeight = (b.durationMinutes / 60.0) * hourHeight;

            return Positioned(
              top: topPos,
              left: 75,
              right: 10,
              height: blockHeight.clamp(40.0, 180.0),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BookingDetailScreen(
                        bookingId: b.id,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: b.status.tint,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: b.status.color, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        decoration: BoxDecoration(
                          color: b.status.color,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${b.customerName} (${b.tableName})',
                              style: AppTheme.dmSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: b.status.color,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${b.guests} guests • ${b.arrivalTimeStr}',
                              style: AppTheme.dmSans(
                                fontSize: 11,
                                color: AppColors.textCharcoal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // --- WEEK 7-DAY STRIP VIEW ---
  Widget _buildWeekView(
      BuildContext context, BookingsViewModel vm, DateTime date) {
    final startOfWeek = date.subtract(Duration(days: date.weekday % 7));
    final weekDays = List.generate(7, (i) => startOfWeek.add(Duration(days: i)));
    final dayBookings = vm.bookingsForDate(vm.selectedCalendarDate);

    return Column(
      children: [
        // 7-day strip
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: weekDays.map((d) {
              final isSelected = d.year == date.year &&
                  d.month == date.month &&
                  d.day == date.day;
              final count = vm.bookingsForDate(d).length;

              return Expanded(
                child: GestureDetector(
                  onTap: () => vm.setSelectedCalendarDate(d),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryOrange
                          : AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primaryOrange
                            : AppColors.inputBorder,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _getShortDayName(d.weekday),
                          style: AppTheme.dmSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? AppColors.textCharcoal
                                : AppColors.mutedGray,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${d.day}',
                          style: AppTheme.dmSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textCharcoal,
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (count > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.textCharcoal
                                  : AppColors.softCreamCard,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$count',
                              style: AppTheme.dmSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.burntOrange,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 12),

        // Selected Day Bookings Cards List
        Expanded(
          child: dayBookings.isEmpty
              ? _buildCalendarEmpty()
              : ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(
                      left: 24, right: 24, top: 4, bottom: 80),
                  itemCount: dayBookings.length,
                  itemBuilder: (context, idx) {
                    final b = dayBookings[idx];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: BookingCard(
                        booking: b,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BookingDetailScreen(
                                bookingId: b.id,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // --- MONTH GRID VIEW ---
  Widget _buildMonthView(
      BuildContext context, BookingsViewModel vm, DateTime date) {
    final firstOfMonth = DateTime(date.year, date.month, 1);
    final daysInMonth = DateTime(date.year, date.month + 1, 0).day;
    final leadingEmpty = firstOfMonth.weekday % 7;

    final today = DateTime.now();
    final dayBookings = vm.bookingsForDate(vm.selectedCalendarDate);

    return Column(
      children: [
        // Day Labels Row (Sun..Sat)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                .map((label) => Expanded(
                      child: Text(
                        label,
                        style: AppTheme.dmSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.mutedGray,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ))
                .toList(),
          ),
        ),

        const SizedBox(height: 8),

        // Month Grid
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: leadingEmpty + daysInMonth,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 1.2,
            ),
            itemBuilder: (context, idx) {
              if (idx < leadingEmpty) return const SizedBox();

              final dayNum = idx - leadingEmpty + 1;
              final cellDate = DateTime(date.year, date.month, dayNum);

              final isSelected = cellDate.year == date.year &&
                  cellDate.month == date.month &&
                  cellDate.day == date.day;

              final isTodayCell = cellDate.year == today.year &&
                  cellDate.month == today.month &&
                  cellDate.day == today.day;

              final count = vm.bookingsForDate(cellDate).length;

              return GestureDetector(
                onTap: () => vm.setSelectedCalendarDate(cellDate),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryOrange
                        : AppColors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isTodayCell
                          ? AppColors.burntOrange
                          : AppColors.inputBorder,
                      width: isTodayCell ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNum',
                        style: AppTheme.dmSans(
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: isSelected
                              ? AppColors.textCharcoal
                              : AppColors.textCharcoal,
                        ),
                      ),
                      if (count > 0)
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? AppColors.textCharcoal
                                : AppColors.burntOrange,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        // Selected Day Bookings Cards List
        Expanded(
          child: dayBookings.isEmpty
              ? _buildCalendarEmpty()
              : ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(
                      left: 24, right: 24, top: 4, bottom: 80),
                  itemCount: dayBookings.length,
                  itemBuilder: (context, idx) {
                    final b = dayBookings[idx];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: BookingCard(
                        booking: b,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BookingDetailScreen(
                                bookingId: b.id,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildCalendarEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.event_busy_rounded,
                size: 40, color: AppColors.mutedGray),
            const SizedBox(height: 8),
            Text(
              'No bookings on this date',
              style: AppTheme.dmSans(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textCharcoal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getMonthName(int m) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return months[m - 1];
  }

  String _getShortDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }
}
