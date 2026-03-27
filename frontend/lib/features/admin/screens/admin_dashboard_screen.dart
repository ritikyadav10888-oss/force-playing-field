import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:turf_booking_app/core/constants/app_colors.dart';
import 'package:turf_booking_app/features/admin/widgets/admin_sidebar.dart';
import 'package:turf_booking_app/core/router/app_router.dart';
import 'package:turf_booking_app/features/admin/widgets/stat_card.dart';
import 'package:turf_booking_app/features/profile/providers/profile_provider.dart';
import 'package:turf_booking_app/features/auth/providers/auth_provider.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(adminProfileProvider);
    final user = ref.watch(userProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 1100;
        
        return Scaffold(
          backgroundColor: AppColors.bgDark,
          drawer: isMobile ? const Drawer(child: AdminSidebar(currentPath: AppRoutes.admin)) : null,
          appBar: isMobile ? AppBar(
            backgroundColor: AppColors.bgCard,
            elevation: 0,
            title: const Text('Admin Dashboard', style: TextStyle(fontFamily: 'Lexend', color: AppColors.textPrimary)),
            iconTheme: const IconThemeData(color: AppColors.textPrimary),
          ) : null,
          body: Row(
            children: [
              if (!isMobile) const AdminSidebar(currentPath: AppRoutes.admin),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(isMobile ? 20 : 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(isMobile, profileAsync.value?['full_name'] ?? user?.email?.split('@')[0] ?? 'Admin'),
                      SizedBox(height: isMobile ? 24 : 40),
                      _buildStatsGrid(isMobile),
                      SizedBox(height: isMobile ? 24 : 40),
                      if (isMobile) ...[
                        _buildRecentBookings(),
                        const SizedBox(height: 24),
                        _buildActiveTurfs(),
                      ] else
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 2, child: _buildRecentBookings()),
                            const SizedBox(width: 32),
                            Expanded(flex: 1, child: _buildActiveTurfs()),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(bool isMobile, String name) {
    return Wrap(
      spacing: 24,
      runSpacing: 16,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, $name',
              style: const TextStyle(
                fontFamily: 'Lexend',
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const Text(
              'Real-time metrics and arena performance',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.download_rounded),
              label: const Text('Export data'),
            ),
            const SizedBox(width: 16),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add_rounded),
              label: const Text('New Venue'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsGrid(bool isMobileScreen) {
    return Wrap(
      spacing: 24,
      runSpacing: 24,
      children: [
        _buildResponsiveStat(
          isMobileScreen,
          title: 'Total Revenue',
          value: '₹1,24,500',
          icon: Icons.currency_rupee_rounded,
          trend: '+12.5%',
        ),
        _buildResponsiveStat(
          isMobileScreen,
          title: 'Active Bookings',
          value: '428',
          icon: Icons.confirmation_number_rounded,
          trend: '+8.2%',
        ),
        _buildResponsiveStat(
          isMobileScreen,
          title: 'Total Users',
          value: '12.4k',
          icon: Icons.people_alt_rounded,
          trend: '+15.3%',
        ),
        _buildResponsiveStat(
          isMobileScreen,
          title: 'Avg. Rating',
          value: '4.8',
          icon: Icons.star_rounded,
          trend: '-0.1%',
          isPositive: false,
        ),
      ],
    );
  }

  Widget _buildResponsiveStat(bool isMobile, {required String title, required String value, required IconData icon, required String trend, bool isPositive = true}) {
    return SizedBox(
      width: isMobile ? double.infinity : (800 < 1200 ? 300 : 250), // Responsive width
      child: StatCard(
        title: title,
        value: value,
        icon: icon,
        trend: trend,
        isPositive: isPositive,
      ),
    );
  }

  Widget _buildRecentBookings() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Bookings',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          _buildBookingRow('Striker Zone', '24 Mar, 06:00 PM', '₹1,200', 'Confirmed'),
          const Divider(height: 32, color: AppColors.border),
          _buildBookingRow('Green Arena', '24 Mar, 04:30 PM', '₹800', 'Pending'),
          const Divider(height: 32, color: AppColors.border),
          _buildBookingRow('Champions Court', '24 Mar, 02:00 PM', '₹1,500', 'Confirmed'),
          const Divider(height: 32, color: AppColors.border),
          _buildBookingRow('Power Play', '23 Mar, 10:00 PM', '₹1,000', 'Completed'),
        ],
      ),
    );
  }

  Widget _buildBookingRow(String venue, String time, String price, String status) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.bgDark,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.sports_soccer_rounded, color: AppColors.primary, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(venue, style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              Text(time, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.textSecondary)),
            ],
          ),
        ),
        Flexible(child: Text(price, style: const TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w700, color: AppColors.textPrimary))),
        const SizedBox(width: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _getStatusColor(status).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            status,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _getStatusColor(status),
            ),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Confirmed': return Colors.green;
      case 'Pending': return Colors.orange;
      case 'Completed': return AppColors.primary;
      default: return Colors.grey;
    }
  }

  Widget _buildActiveTurfs() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Popular Venues',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          _buildPopularVenue('Striker Zone', '42 Bookings today'),
          const SizedBox(height: 20),
          _buildPopularVenue('Champions Court', '38 Bookings today'),
          const SizedBox(height: 20),
          _buildPopularVenue('Green Arena', '24 Bookings today'),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {},
              child: const Text('View All Venues'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularVenue(String name, String trend) {
    return Row(
      children: [
        const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
              Text(trend, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }
}
