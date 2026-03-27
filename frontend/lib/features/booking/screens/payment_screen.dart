import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:turf_booking_app/core/constants/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:turf_booking_app/features/booking/repositories/booking_repository.dart';
import 'package:turf_booking_app/core/services/supabase_service.dart';
import 'package:turf_booking_app/core/router/app_router.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> data;
  const PaymentScreen({super.key, required this.data});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  String _method = 'upi';
  bool _loading = false;

  double get _total => (widget.data['total'] as num?)?.toDouble() ?? 0;

  Future<void> _pay() async {
    setState(() => _loading = true);
    
    try {
      final user = ref.read(supabaseServiceProvider).auth.currentUser;
      if (user == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User not logged in')));
          setState(() => _loading = false);
        }
        return;
      }

      final bookingId = await ref.read(bookingRepositoryProvider).createBooking(
        userId: user.id,
        slotId: widget.data['slotId'],
        totalPrice: _total,
      );
      
      if (mounted) {
        setState(() => _loading = false);
        if (bookingId != null) {
          context.pushReplacement(AppRoutes.bookingConfirmation, extra: bookingId);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking failed')));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        setState(() => _loading = false);
      }
    }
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
        title: const Text('Payment'),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Amount header
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [AppColors.primary, AppColors.accent], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.account_balance_wallet_rounded, color: AppColors.textInverse, size: 32),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Amount to Pay', style: TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.textInverse, fontWeight: FontWeight.w500)),
                            Text('₹${_total.toInt()}', style: const TextStyle(fontFamily: 'Poppins', fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.textInverse)),
                          ],
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 400.ms),

                  const SizedBox(height: 28),

                  const Text('Select Payment Method', style: TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  const SizedBox(height: 14),

                  // Payment options
                  ...[
                    _PayOption(id: 'upi', icon: '⚡', title: 'UPI Payment', subtitle: 'Google Pay, PhonePe, Paytm'),
                    _PayOption(id: 'card', icon: '💳', title: 'Debit / Credit Card', subtitle: 'Visa, Mastercard, RuPay'),
                    _PayOption(id: 'netbanking', icon: '🏦', title: 'Net Banking', subtitle: 'All major banks'),
                    _PayOption(id: 'wallet', icon: '👛', title: 'Wallets', subtitle: 'Paytm, Amazon Pay, MobiKwik'),
                  ].map((opt) => _PaymentOption(
                    option: opt,
                    selected: _method == opt.id,
                    onTap: () => setState(() => _method = opt.id),
                  )),

                  const SizedBox(height: 20),

                  // UPI field
                  if (_method == 'upi') ...[
                    const Text('UPI ID', style: TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                    const SizedBox(height: 8),
                    TextFormField(
                      style: const TextStyle(fontFamily: 'Poppins', color: AppColors.textPrimary),
                      decoration: const InputDecoration(
                        hintText: 'yourname@upi',
                        prefixIcon: Icon(Icons.alternate_email_rounded),
                      ),
                    ).animate().fadeIn(duration: 300.ms),
                    const SizedBox(height: 16),
                  ],

                  // Security badge
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.verified_user_rounded, color: AppColors.success, size: 18),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '100% secure payments. Your data is encrypted with 256-bit SSL.',
                            style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.textSecondary, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Pay button
          Container(
            padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
            decoration: const BoxDecoration(
              color: AppColors.bgCard,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _pay,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textInverse,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _loading
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.textInverse))
                    : Text(
                        'Pay ₹${_total.toInt()}',
                        style: const TextStyle(fontFamily: 'Poppins', fontSize: 17, fontWeight: FontWeight.w700),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PayOption {
  final String id, icon, title, subtitle;
  const _PayOption({required this.id, required this.icon, required this.title, required this.subtitle});
}

class _PaymentOption extends StatelessWidget {
  final _PayOption option;
  final bool selected;
  final VoidCallback onTap;
  const _PaymentOption({required this.option, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withOpacity(0.05) : AppColors.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: selected ? 1.5 : 1),
        ),
        child: Row(
          children: [
            Text(option.icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(option.title, style: TextStyle(fontFamily: 'Poppins', fontSize: 14, fontWeight: FontWeight.w600, color: selected ? AppColors.primary : AppColors.textPrimary)),
                  Text(option.subtitle, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 20, height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.primary : Colors.transparent,
                border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: 2),
              ),
              child: selected ? const Icon(Icons.check, size: 12, color: AppColors.textInverse) : null,
            ),
          ],
        ),
      ),
    );
  }
}

