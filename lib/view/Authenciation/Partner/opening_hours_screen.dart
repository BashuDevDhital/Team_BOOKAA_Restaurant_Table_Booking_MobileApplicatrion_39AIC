import 'package:flutter/material.dart';
import '../Widgets/app_theme.dart';
import '../Widgets/partner_widgets.dart';
import '../../partner/queue/block_tables_screen.dart';
import 'partner_models.dart';
import 'tables/table_models.dart';

// =============================================================================
// 1. OPENING HOURS & CLOSURES MANAGEMENT SCREEN
// =============================================================================
class OpeningHoursScreen extends StatefulWidget {
  const OpeningHoursScreen({super.key});

  @override
  State<OpeningHoursScreen> createState() => _OpeningHoursScreenState();
}

class _OpeningHoursScreenState extends State<OpeningHoursScreen> {
  late List<OpeningDay> _days;

  @override
  void initState() {
    super.initState();
    _loadDays();
  }

  void _loadDays() {
    final sessionHours =
        PartnerSession.instance.currentApplication.operatingHours;
    _days = List.generate(sessionHours.length, (index) {
      final h = sessionHours[index];
      return OpeningDay(
        weekday: index + 1,
        dayName: h.dayName,
        isOpen: h.isOpen,
        openTime: _parseTime(h.openTime, const TimeOfDay(hour: 10, minute: 0)),
        closeTime: _parseTime(h.closeTime, const TimeOfDay(hour: 22, minute: 0)),
      );
    });
  }

  TimeOfDay _parseTime(String timeStr, TimeOfDay fallback) {
    try {
      final parts = timeStr.trim().split(' ');
      final times = parts[0].split(':');
      int hour = int.parse(times[0]);
      final minute = int.parse(times[1]);
      if (parts.length > 1 && parts[1].toUpperCase() == 'PM' && hour < 12) {
        hour += 12;
      } else if (parts.length > 1 && parts[1].toUpperCase() == 'AM' && hour == 12) {
        hour = 0;
      }
      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return fallback;
    }
  }

  Future<void> _pickTime(int index, bool isOpenTime) async {
    final day = _days[index];
    final picked = await showTimePicker(
      context: context,
      initialTime: isOpenTime ? day.openTime : day.closeTime,
    );

    if (picked != null) {
      setState(() {
        if (isOpenTime) {
          day.openTime = picked;
        } else {
          day.closeTime = picked;
        }
      });
    }
  }

  void _copySundayToAll() {
    final sunday = _days[0];
    setState(() {
      for (int i = 1; i < _days.length; i++) {
        _days[i].isOpen = sunday.isOpen;
        _days[i].openTime = sunday.openTime;
        _days[i].closeTime = sunday.closeTime;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sunday hours copied to all days!'),
        backgroundColor: AppColors.availabilityGreen,
      ),
    );
  }

  void _saveWeeklyHours() {
    final app = PartnerSession.instance.currentApplication;
    for (int i = 0; i < _days.length; i++) {
      final d = _days[i];
      app.operatingHours[i].isOpen = d.isOpen;
      app.operatingHours[i].openTime = d.openTime.format(context);
      app.operatingHours[i].closeTime = d.closeTime.format(context);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Weekly opening hours saved successfully!'),
        backgroundColor: AppColors.availabilityGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = PartnerSession.instance;

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: AppColors.textCharcoal,
                      size: 22,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(
                    'Opening Hours',
                    style: AppTheme.dmSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textCharcoal,
                    ),
                  ),
                  const PartnerPillHeader(),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Regular Weekly Schedule Card
                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Weekly Schedule',
                                style: AppTheme.dmSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                              GestureDetector(
                                onTap: _copySundayToAll,
                                child: Text(
                                  'Copy Sunday to all',
                                  style: AppTheme.dmSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.burntOrange,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // 7 Days
                          ...List.generate(_days.length, (index) {
                            final day = _days[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 96,
                                    child: Text(
                                      day.dayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.dmSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: day.isOpen
                                            ? AppColors.textCharcoal
                                            : AppColors.mutedGray,
                                      ),
                                    ),
                                  ),
                                  Switch(
                                    value: day.isOpen,
                                    activeThumbColor: AppColors.primaryOrange,
                                    onChanged: (val) {
                                      setState(() {
                                        day.isOpen = val;
                                      });
                                    },
                                  ),
                                  const Spacer(),
                                  if (day.isOpen) ...[
                                    GestureDetector(
                                      onTap: () => _pickTime(index, true),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: AppColors.softCreamCard,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                              color: AppColors.inputBorder),
                                        ),
                                        child: Text(
                                          day.openTime.format(context),
                                          style: AppTheme.dmSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textCharcoal,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 4),
                                      child: Text(
                                        '-',
                                        style: AppTheme.dmSans(
                                            color: AppColors.mutedGray),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => _pickTime(index, false),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: AppColors.softCreamCard,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                              color: AppColors.inputBorder),
                                        ),
                                        child: Text(
                                          day.closeTime.format(context),
                                          style: AppTheme.dmSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textCharcoal,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ] else ...[
                                    Text(
                                      'Closed',
                                      style: AppTheme.dmSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.mutedGray,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          }),

                          const SizedBox(height: 12),

                          PrimaryButton(
                            label: 'Save weekly hours',
                            onPressed: _saveWeeklyHours,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Special Hours & Holidays Section
                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Special Hours & Holidays',
                                style: AppTheme.dmSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.add_circle_outline_rounded,
                                  color: AppColors.burntOrange,
                                  size: 22,
                                ),
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const SpecialHoursScreen(),
                                    ),
                                  );
                                  setState(() {});
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          if (session.specialDays.isEmpty) ...[
                            Text(
                              'No special holiday hours added.',
                              style: AppTheme.dmSans(
                                fontSize: 13,
                                color: AppColors.mutedGray,
                              ),
                            ),
                          ] else ...[
                            ...List.generate(session.specialDays.length, (idx) {
                              final sp = session.specialDays[idx];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.softCreamCard,
                                  borderRadius: BorderRadius.circular(12),
                                  border:
                                      Border.all(color: AppColors.inputBorder),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.event_outlined,
                                      color: AppColors.burntOrange,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            sp.label,
                                            style: AppTheme.dmSans(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textCharcoal,
                                            ),
                                          ),
                                          Text(
                                            '${formatDate(sp.date)} • ${sp.isClosed ? "Closed all day" : "${sp.openTime.format(context)} - ${sp.closeTime.format(context)}"}',
                                            style: AppTheme.dmSans(
                                              fontSize: 12,
                                              color: AppColors.mutedGray,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        color: AppColors.errorRed,
                                        size: 20,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          session.specialDays.removeAt(idx);
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Temporary Closures Section
                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Active Temporary Closures',
                                style: AppTheme.dmSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.add_circle_outline_rounded,
                                  color: AppColors.burntOrange,
                                  size: 22,
                                ),
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const BlockTimeScreen(),
                                    ),
                                  );
                                  setState(() {});
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          if (session.closures.isEmpty) ...[
                            Text(
                              'No active temporary closures.',
                              style: AppTheme.dmSans(
                                fontSize: 13,
                                color: AppColors.mutedGray,
                              ),
                            ),
                          ] else ...[
                            ...List.generate(session.closures.length, (idx) {
                              final cl = session.closures[idx];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.amberBg,
                                  borderRadius: BorderRadius.circular(12),
                                  border:
                                      Border.all(color: AppColors.amberText),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.do_not_disturb_on_rounded,
                                      color: AppColors.amberText,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            cl.reason,
                                            style: AppTheme.dmSans(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.amberText,
                                            ),
                                          ),
                                          Text(
                                            '${formatDate(cl.start)} to ${formatDate(cl.end)}',
                                            style: AppTheme.dmSans(
                                              fontSize: 12,
                                              color: AppColors.textCharcoal,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        color: AppColors.errorRed,
                                        size: 20,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          session.closures.removeAt(idx);
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// 2. SPECIAL HOURS SCREEN
// =============================================================================
class SpecialHoursScreen extends StatefulWidget {
  const SpecialHoursScreen({super.key});

  @override
  State<SpecialHoursScreen> createState() => _SpecialHoursScreenState();
}

class _SpecialHoursScreenState extends State<SpecialHoursScreen> {
  final _labelController = TextEditingController();
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  bool _isClosed = true;
  TimeOfDay _openTime = const TimeOfDay(hour: 10, minute: 0);
  TimeOfDay _closeTime = const TimeOfDay(hour: 18, minute: 0);

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime(bool isOpen) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isOpen ? _openTime : _closeTime,
    );
    if (picked != null) {
      setState(() {
        if (isOpen) {
          _openTime = picked;
        } else {
          _closeTime = picked;
        }
      });
    }
  }

  void _handleSave() {
    if (_labelController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a holiday or event label.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    final newSpecial = SpecialDay(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: _selectedDate,
      label: _labelController.text.trim(),
      isClosed: _isClosed,
      openTime: _openTime,
      closeTime: _closeTime,
    );

    PartnerSession.instance.specialDays.add(newSpecial);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Special hours added successfully!'),
        backgroundColor: AppColors.availabilityGreen,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: AppColors.textCharcoal,
                      size: 22,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(
                    'Add Special Hours',
                    style: AppTheme.dmSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textCharcoal,
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(
                      label: 'Holiday / Event Label *',
                      hint: 'e.g. Dashain Festival, Staff Outing',
                      controller: _labelController,
                    ),

                    const SizedBox(height: 18),

                    Text(
                      'Date *',
                      style: AppTheme.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 8),

                    GestureDetector(
                      onTap: _pickDate,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.inputBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              formatDate(_selectedDate),
                              style: AppTheme.dmSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textCharcoal,
                              ),
                            ),
                            const Icon(
                              Icons.calendar_today_rounded,
                              color: AppColors.burntOrange,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    PartnerCardContainer(
                      child: Column(
                        children: [
                          SwitchListTile(
                            title: Text(
                              'Closed all day',
                              style: AppTheme.dmSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textCharcoal,
                              ),
                            ),
                            value: _isClosed,
                            activeThumbColor: AppColors.primaryOrange,
                            onChanged: (val) {
                              setState(() => _isClosed = val);
                            },
                          ),
                          if (!_isClosed) ...[
                            const Divider(color: AppColors.inputBorder),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Custom Hours:',
                                    style: AppTheme.dmSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    )),
                                Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () => _pickTime(true),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: AppColors.softCreamCard,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          _openTime.format(context),
                                          style: AppTheme.dmSans(
                                              fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    ),
                                    const Text(' - '),
                                    GestureDetector(
                                      onTap: () => _pickTime(false),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: AppColors.softCreamCard,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          _closeTime.format(context),
                                          style: AppTheme.dmSans(
                                              fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    PrimaryButton(
                      label: 'Save special hours',
                      onPressed: _handleSave,
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// 3. BLOCK TIME / CLOSURE SCREEN
// =============================================================================
class BlockTimeScreen extends StatelessWidget {
  const BlockTimeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const BlockTablesScreen();
  }
}
