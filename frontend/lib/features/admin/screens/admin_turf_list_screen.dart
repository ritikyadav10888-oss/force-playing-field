import 'package:flutter/material.dart';
import 'package:turf_booking_app/core/constants/app_colors.dart';
import 'package:turf_booking_app/features/admin/widgets/admin_sidebar.dart';
import 'package:turf_booking_app/core/router/app_router.dart';
import 'package:turf_booking_app/shared/data/mock_data.dart';

class AdminTurfListScreen extends StatelessWidget {
  const AdminTurfListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 1100;

        return Scaffold(
          backgroundColor: AppColors.bgDark,
          drawer: isMobile ? const Drawer(child: AdminSidebar(currentPath: AppRoutes.adminTurfs)) : null,
          appBar: isMobile ? AppBar(
            backgroundColor: AppColors.bgCard,
            elevation: 0,
            title: const Text('Manage Venues', style: TextStyle(fontFamily: 'Lexend', color: AppColors.textPrimary)),
            iconTheme: const IconThemeData(color: AppColors.textPrimary),
          ) : null,
          body: Row(
            children: [
              if (!isMobile) const AdminSidebar(currentPath: AppRoutes.adminTurfs),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(isMobile ? 20 : 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(isMobile),
                      const SizedBox(height: 32),
                      _buildTurfTable(),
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

  Widget _buildHeader(bool isMobile) {
    return Wrap(
      spacing: 24,
      runSpacing: 16,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (!isMobile)
          const Text(
            'Manage Venues',
            style: TextStyle(fontFamily: 'Lexend', fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
          ),
        ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add New Turf'),
        ),
      ],
    );
  }

  Widget _buildTurfTable() {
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
          headingTextStyle: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, color: AppColors.primary),
        dataTextStyle: const TextStyle(fontFamily: 'Poppins', color: AppColors.textPrimary),
        columns: const [
          DataColumn(label: Text('NAME')),
          DataColumn(label: Text('SPORTS')),
          DataColumn(label: Text('PRICE (₹)')),
          DataColumn(label: Text('RATING')),
          DataColumn(label: Text('ACTIONS')),
        ],
        rows: mockTurfs.map((t) => DataRow(cells: [
          DataCell(
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(t.images.first, width: 40, height: 40, fit: BoxFit.cover),
                ),
                const SizedBox(width: 12),
                Text(t.name),
              ],
            ),
          ),
          DataCell(Text(t.sports.join(', '))),
          DataCell(Text('₹${t.pricePerHour}')),
          DataCell(Row(children: [const Icon(Icons.star_rounded, color: Colors.amber, size: 16), const SizedBox(width: 4), Text(t.rating.toString())])),
          DataCell(Row(
            children: [
              IconButton(icon: const Icon(Icons.edit_rounded, color: AppColors.textSecondary), onPressed: () {}),
              IconButton(icon: const Icon(Icons.delete_outline_rounded, color: Colors.red), onPressed: () {}),
            ],
          )),
        ])).toList(),
      ),),
    );
  }
}
