import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:turf_booking_app/core/constants/app_colors.dart';
import 'package:turf_booking_app/core/router/app_router.dart';
import 'package:turf_booking_app/shared/models/turf_model.dart';
import 'package:turf_booking_app/shared/data/mock_data.dart';

class SlotPickerScreen extends StatefulWidget {
  final String turfId;
  const SlotPickerScreen({super.key, required this.turfId});

  @override
  State<SlotPickerScreen> createState() => _SlotPickerScreenState();
}

class _SlotPickerScreenState extends State<SlotPickerScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  String? _selectedStartTime;
  int _duration = 60; // minutes
  late TurfModel _turf;

  static const _timeSlots = [
    '06:00', '07:00', '08:00', '09:00', '10:00', '11:00',
    '12:00', '13:00', '14:00', '15:00', '16:00', '17:00',
    '18:00', '19:00', '20:00', '21:00', '22:00',
  ];

  static const _bookedSlots = ['09:00', '14:00', '19:00'];
  static const _durations = [30, 60, 90, 120];

  @override
  void initState() {
    super.initState();
    _turf = mockTurfs.firstWhere((t) => t.id == widget.turfId, orElse: () => mockTurfs.first);
  }

  double get _totalPrice {
    if (_selectedStartTime == null) return 0;
    return _turf.effectivePrice * _duration / 60;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        leading: BackButton(onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/');
          }
        }),
        title: const Text('Pick a Slot'),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ─── Calendar ──────────────────────────────────────
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: TableCalendar(
                      firstDay: DateTime.now(),
                      lastDay: DateTime.now().add(const Duration(days: 30)),
                      focusedDay: _focusedDay,
                      selectedDayPredicate: (d) => isSameDay(d, _selectedDay),
                      onDaySelected: (selected, focused) {
                        setState(() {
                          _selectedDay = selected;
                          _focusedDay = focused;
                          _selectedStartTime = null;
                        });
                      },
                      calendarStyle: const CalendarStyle(
                        defaultTextStyle: TextStyle(fontFamily: 'Poppins', color: AppColors.textPrimary),
                        weekendTextStyle: TextStyle(fontFamily: 'Poppins', color: AppColors.textSecondary),
                        selectedDecoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                        todayDecoration: BoxDecoration(color: Color(0x4400E676), shape: BoxShape.circle),
                        outsideTextStyle: TextStyle(color: AppColors.textDisabled),
                        disabledTextStyle: TextStyle(color: AppColors.textDisabled),
                      ),
                      headerStyle: const HeaderStyle(
                        titleTextStyle: TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        formatButtonVisible: false,
                        leftChevronIcon: Icon(Icons.chevron_left, color: AppColors.textSecondary),
                        rightChevronIcon: Icon(Icons.chevron_right, color: AppColors.textSecondary),
                      ),
                      daysOfWeekStyle: const DaysOfWeekStyle(
                        weekdayStyle: TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                        weekendStyle: TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDisabled),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ─── Duration picker ────────────────────────────────
                  const Text('Duration', style: TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  const SizedBox(height: 12),
                  Row(
                    children: _durations.map((d) {
                      final sel = _duration == d;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _duration = d),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: sel ? AppColors.primary : AppColors.bgCard,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: sel ? AppColors.primary : AppColors.border),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  d >= 60 ? '${d ~/ 60}h' : '${d}m',
                                  style: TextStyle(fontFamily: 'Poppins', fontSize: 14, fontWeight: FontWeight.w700, color: sel ? AppColors.textInverse : AppColors.textPrimary),
                                ),
                                if (d >= 60)
                                  Text(
                                    d % 60 == 0 ? '' : '+${d % 60}m',
                                    style: TextStyle(fontFamily: 'Poppins', fontSize: 10, color: sel ? AppColors.textInverse.withOpacity(0.7) : AppColors.textDisabled),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  // ─── Time slots ─────────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Slots for ${DateFormat('EEE, d MMM').format(_selectedDay)}',
                        style: const TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Legend
                  Row(
                    children: const [
                      _Legend(color: AppColors.primary, label: 'Available'),
                      SizedBox(width: 16),
                      _Legend(color: AppColors.error, label: 'Booked'),
                      SizedBox(width: 16),
                      _Legend(color: AppColors.bgCardElevated, label: 'Selected'),
                    ],
                  ),
                  const SizedBox(height: 12),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      childAspectRatio: 2.5,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: _timeSlots.length,
                    itemBuilder: (ctx, i) {
                      final slot = _timeSlots[i];
                      final isBooked = _bookedSlots.contains(slot);
                      final isSelected = _selectedStartTime == slot;
                      return GestureDetector(
                        onTap: isBooked ? null : () => setState(() => _selectedStartTime = isSelected ? null : slot),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: isBooked
                                ? AppColors.error.withOpacity(0.08)
                                : isSelected
                                    ? AppColors.primary
                                    : AppColors.bgCard,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isBooked
                                  ? AppColors.error.withOpacity(0.3)
                                  : isSelected
                                      ? AppColors.primary
                                      : AppColors.border,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              slot,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isBooked
                                    ? AppColors.error
                                    : isSelected
                                        ? AppColors.textInverse
                                        : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),

          // ─── Sticky booking summary footer ─────────────────────────
          Container(
            padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
            decoration: const BoxDecoration(
              color: AppColors.bgCard,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedStartTime != null
                            ? '${DateFormat('d MMM').format(_selectedDay)} • $_selectedStartTime'
                            : 'Select a slot',
                        style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                      ),
                      Text(
                        _totalPrice > 0 ? '₹${_totalPrice.toInt()}' : '—',
                        style: const TextStyle(fontFamily: 'Poppins', fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: _selectedStartTime == null
                      ? null
                      : () => context.push(AppRoutes.bookingSummary, extra: {
                            'turfId': _turf.id,
                            'turfName': _turf.name,
                            'turfImage': _turf.primaryImage,
                            'turfAddress': _turf.address,
                            'date': _selectedDay.toIso8601String(),
                            'startTime': _selectedStartTime,
                            'duration': _duration,
                            'price': _totalPrice,
                          }),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textInverse,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Continue', style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12, height: 12,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}

