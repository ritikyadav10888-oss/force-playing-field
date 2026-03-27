import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:turf_booking_app/core/constants/app_colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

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
        title: const Text('Privacy Policy'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Privacy Policy',
              style: TextStyle(
                fontFamily: 'Lexend',
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Effective Date: March 25, 2026',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                color: AppColors.textDisabled,
              ),
            ),
            const SizedBox(height: 32),
            _buildSection(
              '1. Data Collection',
              'We collect personal information including your name, email address, phone number, and booking history to provide and improve our services.',
            ),
            _buildSection(
              '2. Usage of Data',
              'Your information is used to facilitate bookings, process payments, send notifications, and provide customer support. We may also use anonymized data for platform optimization.',
            ),
            _buildSection(
              '3. Data Sharing',
              'We do not sell your personal data. Information is only shared with turf operators (venue details) and payment processors (transaction details) as required to fulfill your requests.',
            ),
            _buildSection(
              '4. Cookies & Tracking',
              'We use cookies and similar technologies to enhance your app experience, remember your preferences, and analyze platform traffic.',
            ),
            _buildSection(
              '5. Data Security',
              'We implement enterprise-grade encryption (SSL/TLS) and secure database practices to protect your information from unauthorized access.',
            ),
            _buildSection(
              '6. User Rights',
              'You have the right to access, correct, or delete your personal data at any time through the profile settings or by contacting our support team.',
            ),
            _buildSection(
              '7. Updates to Policy',
              'We may update this policy periodically. We will notify you of any significant changes via in-app notifications or email.',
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
