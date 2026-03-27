import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:turf_booking_app/core/constants/app_colors.dart';
import 'package:turf_booking_app/core/router/app_router.dart';
import 'package:turf_booking_app/features/turf/providers/turf_provider.dart';
import 'package:turf_booking_app/shared/models/booking_model.dart';

class SlotPickerScreen extends ConsumerStatefulWidget {
  final String turfId;
  const SlotPickerScreen({super.key, required this.turfId});

  @override
  ConsumerState<SlotPickerScreen> createState() => _SlotPickerScreenState();
}

class _SlotPickerScreenState extends ConsumerState<SlotPickerScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  SlotModel? _selectedSlot;
  int _duration = 60; // minutes

  static const _durations = [30, 60, 90, 120];

  @override
  void initState() {
    super.initState();
  }

  double get _totalPrice {
    if (_selectedSlot == null) return 0;
    return _selectedSlot!.price * _duration / 60;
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
                          _selectedSlot = null;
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

                  const SizedBox(height: 12),
                  
                  Consumer(
                    builder: (context, ref, child) {
                      final slotsAsync = ref.watch(FutureProvider((ref) => ref.watch(turfRepositoryProvider).getAvailableSlots(widget.turfId, _selectedDay)));

                      return slotsAsync.when(
                        data: (slots) {
                          if (slots.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('No slots available for this day', style: TextStyle(color: AppColors.textSecondary))));
                          
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              childAspectRatio: 2.5,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                            ),
                            itemCount: slots.length,
                            itemBuilder: (ctx, i) {
                              final slot = slots[i];
                              final isBooked = !slot.isAvailable;
                              final isSelected = _selectedSlot?.id == slot.id;
                              return GestureDetector(
                                onTap: isBooked ? null : () => setState(() => _selectedSlot = isSelected ? null : slot),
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
                                      slot.startTime,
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
                          );
                        },
                        loading: () => const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator())),
                        error: (_, __) => const Center(child: Text('Error loading slots')),
                      );
                    },
                  ),

                  const SizedBox(height: 100),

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
                        _selectedSlot != null
                            ? '${DateFormat('d MMM').format(_selectedDay)} • ${_selectedSlot!.startTime}'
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
                Consumer(
                  builder: (context, ref, child) {
                    final turfAsync = ref.watch(turfProvider(widget.turfId));
                    return turfAsync.when(
                      data: (turf) => ElevatedButton(
                        onPressed: _selectedSlot == null || turf == null
                            ? null
                            : () => context.push(AppRoutes.bookingSummary, extra: {
                                  'turfId': turf.id,
                                  'turfName': turf.name,
                                  'turfImage': turf.primaryImage,
                                  'turfAddress': turf.address,
                                  'date': _selectedDay.toIso8601String(),
                                  'startTime': _selectedSlot!.startTime,
                                  'duration': _duration,
                                  'price': _totalPrice,
                                  'slotId': _selectedSlot!.id,
                                }),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.textInverse,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text('Continue', style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                    );
                  },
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

