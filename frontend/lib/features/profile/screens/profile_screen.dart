import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:turf_booking_app/core/constants/app_colors.dart';
import 'package:turf_booking_app/core/router/app_router.dart';
import 'package:turf_booking_app/features/auth/providers/auth_provider.dart';
import 'package:turf_booking_app/features/profile/providers/profile_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final profileAsync = ref.watch(userProfileProvider);
    final isAdmin = ref.watch(isAdminProvider);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: CustomScrollView(
        slivers: [
          // ─── Header ──────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(gradient: AppColors.heroGradient),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  child: Column(
                    children: [
                      // Avatar + edit
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            width: 96, height: 96,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [AppColors.primary, AppColors.accent], begin: Alignment.topLeft, end: Alignment.bottomRight),
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 20, spreadRadius: 3)],
                            ),
                            child: const Center(
                              child: Text('RY', style: TextStyle(fontFamily: 'Poppins', fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textInverse)),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.push(AppRoutes.editProfile),
                            child: Container(
                              width: 30, height: 30,
                              decoration: BoxDecoration(color: AppColors.bgCard, shape: BoxShape.circle, border: Border.all(color: AppColors.border)),
                              child: const Icon(Icons.edit_rounded, size: 15, color: AppColors.textPrimary),
                            ),
                          ),
                        ],
                      ).animate().scaleXY(begin: 0.5, end: 1.0, duration: 500.ms, curve: Curves.elasticOut),

                      const SizedBox(height: 12),

                      profileAsync.when(
                        data: (profile) => Text(
                          profile?['full_name'] ?? user?.email?.split('@')[0] ?? 'User',
                          style: const TextStyle(fontFamily: 'Poppins', fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                        ).animate(delay: 100.ms).fadeIn(duration: 400.ms),
                        loading: () => const SizedBox(height: 22, width: 100, child: LinearProgressIndicator()),
                        error: (_, __) => const Text('Error loading profile', style: TextStyle(color: AppColors.error)),
                      ),

                      Text(user?.email ?? 'No email', style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.textSecondary))
                          .animate(delay: 150.ms).fadeIn(duration: 400.ms),

                      const SizedBox(height: 20),

                      if (!isAdmin)
                        profileAsync.when(
                          data: (profile) => Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _StatChip(label: 'Bookings', value: profile?['bookings_count']?.toString() ?? '0'),
                              _StatChip(label: 'Sports', value: profile?['sports_interest_count']?.toString() ?? '0'),
                              _StatChip(label: 'Points', value: profile?['loyalty_points']?.toString() ?? '0'),
                            ],
                          ),
                          loading: () => const SizedBox(height: 50),
                          error: (_, __) => const SizedBox(),
                        ).animate(delay: 200.ms).fadeIn(duration: 400.ms),
                      
                      if (isAdmin)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.verified_user_rounded, color: AppColors.primary, size: 20),
                              SizedBox(width: 8),
                              Text('Verified Administrator', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ).animate(delay: 200.ms).fadeIn(duration: 400.ms),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ─── Menu items ───────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Account', style: TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary, letterSpacing: 1.0)),
                  const SizedBox(height: 8),
                  _MenuGroup(items: [
                    if (isAdmin)
                      _MenuItem(
                        icon: Icons.admin_panel_settings_rounded,
                        label: 'Admin Panel',
                        onTap: () => context.push(AppRoutes.admin),
                      ),
                    _MenuItem(icon: Icons.person_outline_rounded, label: 'Edit Profile', onTap: () => context.push(AppRoutes.editProfile)),
                    _MenuItem(icon: Icons.notifications_outlined, label: 'Notifications', onTap: () => context.push(AppRoutes.notifications)),
                    if (!isAdmin) _MenuItem(icon: Icons.location_on_outlined, label: 'Saved Addresses', onTap: () {}),
                    if (!isAdmin) _MenuItem(icon: Icons.payment_rounded, label: 'Payment Methods', onTap: () {}),
                  ]),

                  const SizedBox(height: 20),
                  const Text('Support', style: TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary, letterSpacing: 1.0)),
                  const SizedBox(height: 8),
                  _MenuGroup(items: [
                    _MenuItem(icon: Icons.help_outline_rounded, label: 'Help & Support', onTap: () => context.push(AppRoutes.helpSupport)),
                    _MenuItem(icon: Icons.policy_outlined, label: 'Privacy Policy', onTap: () => context.push(AppRoutes.privacyPolicy)),
                    _MenuItem(icon: Icons.description_outlined, label: 'Terms of Service', onTap: () => context.push(AppRoutes.termsService)),
                    _MenuItem(icon: Icons.star_outline_rounded, label: 'Rate the App', onTap: () {}),
                  ]),

                  const SizedBox(height: 20),
                  _MenuGroup(items: [
                    _MenuItem(
                      icon: Icons.logout_rounded,
                      label: 'Sign Out',
                      onTap: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            backgroundColor: AppColors.bgCard,
                            title: const Text('Sign Out', style: TextStyle(color: AppColors.textPrimary)),
                            content: const Text('Are you sure you want to sign out?', style: TextStyle(color: AppColors.textSecondary)),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Sign Out', style: TextStyle(color: AppColors.error)),
                              ),
                            ],
                          ),
                        );

                        if (confirmed == true) {
                          await ref.read(authControllerProvider.notifier).signOut();
                          if (context.mounted) {
                            context.go(AppRoutes.login);
                          }
                        }
                      },
                      isDestructive: true,
                    ),
                  ]),

                  const SizedBox(height: 24),
                  const Center(
                    child: Text('Force Playing Field v1.0.0', style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.textDisabled)),
                  ),
                ],
              ).animate().fadeIn(duration: 500.ms, delay: 200.ms),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label, value;
  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontFamily: 'Poppins', fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.primary)),
          Text(label, style: const TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _MenuGroup extends StatelessWidget {
  final List<_MenuItem> items;
  const _MenuGroup({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          final isLast = i == items.length - 1;
          return Column(
            children: [
              GestureDetector(
                onTap: item.onTap,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Icon(item.icon, size: 20, color: item.isDestructive ? AppColors.error : AppColors.textSecondary),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(item.label, style: TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w500, color: item.isDestructive ? AppColors.error : AppColors.textPrimary)),
                      ),
                      if (!item.isDestructive)
                        const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textDisabled),
                    ],
                  ),
                ),
              ),
              if (!isLast) const Divider(color: AppColors.border, height: 0, indent: 50),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;
  const _MenuItem({required this.icon, required this.label, required this.onTap, this.isDestructive = false});
}

