import 'package:flutter/material.dart';
import 'package:turf_booking_app/core/constants/app_colors.dart';
import 'package:turf_booking_app/features/admin/widgets/admin_sidebar.dart';
import 'package:turf_booking_app/core/router/app_router.dart';

class AdminUserListScreen extends StatelessWidget {
  const AdminUserListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 1100;

        return Scaffold(
          backgroundColor: AppColors.bgDark,
          drawer: isMobile ? const Drawer(child: AdminSidebar(currentPath: AppRoutes.adminUsers)) : null,
          appBar: isMobile ? AppBar(
            backgroundColor: AppColors.bgCard,
            elevation: 0,
            title: const Text('User Management', style: TextStyle(fontFamily: 'Lexend', color: AppColors.textPrimary)),
            iconTheme: const IconThemeData(color: AppColors.textPrimary),
          ) : null,
          body: Row(
            children: [
              if (!isMobile) const AdminSidebar(currentPath: AppRoutes.adminUsers),
              const Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people_outline_rounded, size: 64, color: AppColors.primary),
                      SizedBox(height: 16),
                      Text(
                        'User Management',
                        style: TextStyle(fontFamily: 'Lexend', fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                      ),
                      Text(
                        'Coming soon in Phase 8.2',
                        style: TextStyle(fontFamily: 'Poppins', color: AppColors.textSecondary),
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
}
