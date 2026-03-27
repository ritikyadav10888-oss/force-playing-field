import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:turf_booking_app/core/constants/app_colors.dart';

class TermsServiceScreen extends StatelessWidget {
  const TermsServiceScreen({super.key});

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
        title: const Text('Terms of Service'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Terms of Service',
              style: TextStyle(
                fontFamily: 'Lexend',
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Last updated: March 25, 2026',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                color: AppColors.textDisabled,
              ),
            ),
            const SizedBox(height: 32),
            _buildSection(
              '1. Introduction',
              'Welcome to Kinetic Arena. By accessing or using our platform, you agree to comply with and be bound by these Terms of Service. Please read them carefully before making any bookings.',
            ),
            _buildSection(
              '2. User Eligibility',
              'You must be at least 13 years of age to use this platform. By creating an account, you represent that all information provided is accurate and that you will maintain the security of your account credentials.',
            ),
            _buildSection(
              '3. Booking & Payment',
              'All bookings are subject to availability. Payments must be made in full through our secure gateway. Kinetic Arena acts as a facilitator between users and turf operators.',
            ),
            _buildSection(
              '4. Cancellation Policy',
              'Users may cancel bookings up to 4 hours before the scheduled time for a full refund. Cancellations made within the 4-hour window are subject to forfeiture of the booking fee.',
            ),
            _buildSection(
              '5. Code of Conduct',
              'Users are expected to follow the specific rules of each venue. Any damage to turf property or unsportsmanlike behavior may result in immediate suspension of the user account without refund.',
            ),
            _buildSection(
              '6. Limitation of Liability',
              'Kinetic Arena is not responsible for any physical injuries sustained at venues or for any loss of personal belongings. Users play at their own risk.',
            ),
            _buildSection(
              '7. Intellectual Property',
              'The platform design, logos, and content are the exclusive property of Force Sports Enterprise. Any unauthorized reproduction is strictly prohibited.',
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
