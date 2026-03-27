import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:turf_booking_app/core/constants/app_colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:turf_booking_app/core/router/app_router.dart';
import 'package:turf_booking_app/features/auth/providers/auth_provider.dart';
import 'package:turf_booking_app/features/profile/providers/profile_provider.dart';

class AdminSidebar extends ConsumerWidget {
  final String currentPath;

  const AdminSidebar({
    super.key,
    required this.currentPath,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(adminProfileProvider);
    final user = ref.watch(userProvider);

    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: AppColors.bgCard,
        border: Border(
          right: BorderSide(color: AppColors.border),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(profileAsync, user),
          const SizedBox(height: 32),
          _buildNavItem(
            context,
            ref,
            icon: Icons.dashboard_rounded,
            label: 'Dashboard',
            path: AppRoutes.admin,
          ),
          _buildNavItem(
            context,
            ref,
            icon: Icons.stadium_rounded,
            label: 'Venues',
            path: AppRoutes.adminTurfs,
          ),
          _buildNavItem(
            context,
            ref,
            icon: Icons.book_online_rounded,
            label: 'Bookings',
            path: AppRoutes.adminBookings,
          ),
          _buildNavItem(
            context,
            ref,
            icon: Icons.people_rounded,
            label: 'Users',
            path: AppRoutes.adminUsers,
          ),
          _buildNavItem(
            context,
            ref,
            icon: Icons.person_rounded,
            label: 'Profile',
            path: AppRoutes.profile,
          ),
          const Spacer(),
          _buildNavItem(
            context,
            ref,
            icon: Icons.logout_rounded,
            label: 'Logout',
            path: AppRoutes.login,
            isAction: true,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildHeader(AsyncValue<Map<String, dynamic>?> profileAsync, User? user) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.accent],
                  ),
                ),
                child: Center(
                  child: profileAsync.when(
                    data: (profile) {
                      final name = profile?['full_name'] ?? user?.email ?? 'A';
                      return Text(
                        name[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      );
                    },
                    loading: () => const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    error: (_, __) => const Icon(Icons.person, color: Colors.white, size: 20),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'FORCE ADMIN',
                      style: TextStyle(
                        fontFamily: 'Lexend',
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    profileAsync.when(
                      data: (profile) => Text(
                        profile?['full_name'] ?? 'Administrator',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      loading: () => const SizedBox(height: 12),
                      error: (_, __) => const SizedBox(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: AppColors.border),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    WidgetRef ref, {
    required IconData icon,
    required String label,
    required String path,
    bool isAction = false,
  }) {
    final isSelected = currentPath == path;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        key: ValueKey(path),
        onTap: () {
          if (isAction) {
            ref.read(authControllerProvider.notifier).signOut();
          } else {
            context.go(path);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary.withOpacity(0.3) : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
