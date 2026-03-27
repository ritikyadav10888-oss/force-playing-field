import 'package:flutter/material.dart';
import 'package:turf_booking_app/core/constants/app_colors.dart';
import 'package:turf_booking_app/features/admin/widgets/admin_sidebar.dart';
import 'package:turf_booking_app/core/router/app_router.dart';
import 'package:turf_booking_app/shared/data/mock_data.dart';
import 'package:intl/intl.dart';

class AdminBookingListScreen extends StatelessWidget {
  const AdminBookingListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 1100;

        return Scaffold(
          backgroundColor: AppColors.bgDark,
          drawer: isMobile ? const Drawer(child: AdminSidebar(currentPath: AppRoutes.adminBookings)) : null,
          appBar: isMobile ? AppBar(
            backgroundColor: AppColors.bgCard,
            elevation: 0,
            title: const Text('All Reservations', style: TextStyle(fontFamily: 'Lexend', color: AppColors.textPrimary)),
            iconTheme: const IconThemeData(color: AppColors.textPrimary),
          ) : null,
          body: Row(
            children: [
              if (!isMobile) const AdminSidebar(currentPath: AppRoutes.adminBookings),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(isMobile ? 20 : 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isMobile)
                        const Text(
                          'All Reservations',
                          style: TextStyle(fontFamily: 'Lexend', fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                        ),
                      if (!isMobile) const SizedBox(height: 32),
                      _buildBookingTable(),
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

  Widget _buildBookingTable() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('ID')),
            DataColumn(label: Text('VENUE')),
            DataColumn(label: Text('DATE/TIME')),
            DataColumn(label: Text('AMOUNT')),
            DataColumn(label: Text('STATUS')),
            DataColumn(label: Text('ACTIONS')),
          ],
          rows: mockBookings.map((b) => DataRow(cells: [
            DataCell(Text(b.id, style: const TextStyle(fontWeight: FontWeight.w700))),
            DataCell(Text(b.turfName)),
            DataCell(Text('${DateFormat('dd MMM').format(b.date)} | ${b.startTime}')),
            DataCell(Text('₹${b.totalAmount}')),
            DataCell(_buildStatusBadge(b.status.name)),
            DataCell(TextButton(onPressed: () {}, child: const Text('View Details'))),
          ])).toList(),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        status.toUpperCase(),
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.primary),
      ),
    );
  }
}
