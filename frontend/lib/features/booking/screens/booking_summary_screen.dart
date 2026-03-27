import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:turf_booking_app/core/constants/app_colors.dart';
import 'package:turf_booking_app/core/router/app_router.dart';

class BookingSummaryScreen extends StatelessWidget {
  final Map<String, dynamic> data;
  const BookingSummaryScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final turfName = data['turfName'] as String? ?? 'Turf';
    final turfAddress = data['turfAddress'] as String? ?? '';
    final turfImage = data['turfImage'] as String? ?? '';
    final dateStr = data['date'] as String? ?? '';
    final startTime = data['startTime'] as String? ?? '';
    final duration = data['duration'] as int? ?? 60;
    final price = (data['price'] as num?)?.toDouble() ?? 0;
    final date = dateStr.isNotEmpty ? DateTime.parse(dateStr) : DateTime.now();

    final platformFee = (price * 0.03).ceilToDouble();
    final tax = (price * 0.18).ceilToDouble();
    final total = price + platformFee + tax;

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
        title: const Text('Booking Summary'),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Turf card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: 80, height: 80,
                            child: turfImage.isNotEmpty
                                ? Image.network(turfImage, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholderImg())
                                : _placeholderImg(),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(turfName, style: const TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.location_on_rounded, size: 12, color: AppColors.textSecondary),
                                  const SizedBox(width: 4),
                                  Expanded(child: Text(turfAddress, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Booking details
                  _SectionTitle(title: 'Booking Details'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        _DetailRow(icon: Icons.calendar_today_rounded, label: 'Date', value: DateFormat('EEE, d MMMM yyyy').format(date)),
                        const Divider(color: AppColors.border, height: 20),
                        _DetailRow(icon: Icons.access_time_rounded, label: 'Time', value: '$startTime • ${duration >= 60 ? '${duration ~/ 60}hr' : '${duration}min'}'),
                        const Divider(color: AppColors.border, height: 20),
                        _DetailRow(icon: Icons.sports_soccer_rounded, label: 'Sport', value: 'Football'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Price breakdown
                  _SectionTitle(title: 'Price Breakdown'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        _PriceRow(label: 'Slot Price', value: '₹${price.toInt()}'),
                        const SizedBox(height: 10),
                        _PriceRow(label: 'Platform Fee (3%)', value: '₹${platformFee.toInt()}'),
                        const SizedBox(height: 10),
                        _PriceRow(label: 'GST (18%)', value: '₹${tax.toInt()}'),
                        const Divider(color: AppColors.border, height: 24),
                        _PriceRow(label: 'Total Amount', value: '₹${total.toInt()}', isTotal: true),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Cancellation policy
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.warning.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded, color: AppColors.warning, size: 18),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Free cancellation up to 24 hours before your booking. Cancellations within 24 hours are non-refundable.',
                            style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.warning, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // CTA
          Container(
            padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
            decoration: const BoxDecoration(
              color: AppColors.bgCard,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Payable', style: TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.textSecondary)),
                    Text('₹${total.toInt()}', style: const TextStyle(fontFamily: 'Poppins', fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.primary)),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => context.push(AppRoutes.payment, extra: {
                      ...data,
                      'total': total,
                    }),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.textInverse,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Proceed to Payment', style: TextStyle(fontFamily: 'Poppins', fontSize: 17, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholderImg() => Container(
    color: AppColors.bgCardElevated,
    child: const Icon(Icons.sports_soccer_rounded, size: 32, color: AppColors.textDisabled),
  );
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: const TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
  );
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _DetailRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.textSecondary)),
        const Spacer(),
        Text(value, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;
  const _PriceRow({required this.label, required this.value, this.isTotal = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: isTotal ? 15 : 13,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
            color: isTotal ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: isTotal ? 16 : 13,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w500,
            color: isTotal ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

