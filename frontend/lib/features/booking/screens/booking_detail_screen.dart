import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:turf_booking_app/core/constants/app_colors.dart';
import 'package:turf_booking_app/shared/data/mock_data.dart';

class BookingDetailScreen extends StatelessWidget {
  final String bookingId;
  const BookingDetailScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context) {
    final booking = mockBookings.firstWhere(
      (b) => b.id == bookingId,
      orElse: () => mockBookings.first,
    );

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        leading: BackButton(onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/bookings');
          }
        }),
        title: const Text('Booking Details'),
        actions: [
          IconButton(icon: const Icon(Icons.share_rounded), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Turf image
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: double.infinity, height: 160,
                child: Image.network(
                  booking.turfImage,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: AppColors.bgCardElevated),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(booking.turfName, style: const TextStyle(fontFamily: 'Poppins', fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.location_on_rounded, size: 13, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Expanded(child: Text(booking.turfAddress, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.textSecondary))),
            ]),
            const SizedBox(height: 20),

            _DetailSection(title: 'Booking Info', items: [
              _Item('Booking ID', booking.id),
              _Item('Date', DateFormat('EEE, d MMMM yyyy').format(booking.date)),
              _Item('Time', '${booking.startTime} – ${booking.endTime}'),
              _Item('Sport', booking.sports.join(', ')),
              _Item('Status', booking.status.name.toUpperCase()),
            ]),
            const SizedBox(height: 16),

            _DetailSection(title: 'Payment Info', items: [
              _Item('Amount Paid', '₹${booking.totalAmount.toInt()}'),
              _Item('Payment Method', booking.paymentMethod),
              if (booking.paymentId != null) _Item('Payment ID', booking.paymentId!),
              _Item('Booked On', DateFormat('d MMM yyyy').format(booking.createdAt)),
            ]),

            if (booking.cancellationReason != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.error.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.cancel_outlined, color: AppColors.error, size: 18),
                    const SizedBox(width: 10),
                    Expanded(child: Text('Cancellation reason: ${booking.cancellationReason}', style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.error, height: 1.5))),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 32),

            if (booking.isCancellable)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: AppColors.error),
                    foregroundColor: AppColors.error,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Cancel Booking', style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  final String title;
  final List<_Item> items;
  const _DetailSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: items.asMap().entries.map((e) {
              final isLast = e.key == items.length - 1;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(e.value.label, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.textSecondary)),
                        Text(e.value.value, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      ],
                    ),
                  ),
                  if (!isLast) const Divider(color: AppColors.border, height: 0),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _Item {
  final String label, value;
  const _Item(this.label, this.value);
}

