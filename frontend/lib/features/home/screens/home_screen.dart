import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:turf_booking_app/core/constants/app_colors.dart';
import 'package:turf_booking_app/core/constants/app_constants.dart';
import 'package:turf_booking_app/core/router/app_router.dart';
import 'package:turf_booking_app/features/auth/providers/auth_provider.dart';
import 'package:turf_booking_app/features/profile/providers/profile_provider.dart';
import 'package:turf_booking_app/shared/models/turf_model.dart';
import 'package:turf_booking_app/features/turf/providers/turf_provider.dart';
import 'package:turf_booking_app/features/home/widgets/turf_list_card.dart';

// ─────────────────────────── Home Screen ────────────────────────────────────
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _selectedSport = 'All';
  final _sports = ['All', ...AppConstants.sports];

  List<TurfModel> _getFiltered(List<TurfModel> turfs) {
    if (_selectedSport == 'All') return turfs;
    return turfs.where((t) => t.sports.contains(_selectedSport)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final profileAsync = ref.watch(profileProvider);
    final turfsAsync = ref.watch(turfsProvider);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: CustomScrollView(
        slivers: [
          // ─── App bar / hero ──────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: AppColors.heroGradient,
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top row
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Good Morning! 👋',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                profileAsync.when(
                                  data: (profile) => Text(
                                    profile?['full_name'] ?? user?.email?.split('@')[0] ?? 'User',
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  loading: () => const SizedBox(height: 20),
                                  error: (_, __) => const Text('Error', style: TextStyle(color: AppColors.error)),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.push(AppRoutes.notifications),
                            child: Container(
                              width: 44, height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.bgCard,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Stack(
                                children: [
                                  const Center(
                                    child: Icon(Icons.notifications_outlined, color: AppColors.textPrimary, size: 22),
                                  ),
                                  Positioned(
                                    top: 8, right: 8,
                                    child: Container(
                                      width: 8, height: 8,
                                      decoration: const BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => context.push(AppRoutes.profile),
                            child: Container(
                              width: 44, height: 44,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [AppColors.primary, AppColors.accent],
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Center(
                                child: profileAsync.when(
                                  data: (profile) {
                                    final name = profile?['full_name'] ?? user?.email ?? 'U';
                                    final initials = name.trim().split(' ').map((e) => e[0].toUpperCase()).take(2).join();
                                    return Text(initials, style: const TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textInverse));
                                  },
                                  loading: () => const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  error: (_, __) => const Icon(Icons.person, color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(duration: 400.ms),

                      const SizedBox(height: 24),

                      // Search bar
                      GestureDetector(
                        onTap: () => context.push(AppRoutes.search),
                        child: Container(
                          height: 52,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppColors.bgInput,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 20),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Search turfs, sports, areas...',
                                  style: TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.textDisabled),
                                ),
                              ),
                              Icon(Icons.tune_rounded, color: AppColors.textSecondary, size: 20),
                            ],
                          ),
                        ),
                      ).animate(delay: 100.ms).fadeIn(duration: 400.ms),

                      const SizedBox(height: 20),

                      // Location
                      Row(
                        children: [
                          const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 16),
                          const SizedBox(width: 4),
                          const Text(
                            'Bangalore, KA',
                            style: TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary, size: 18),
                        ],
                      ).animate(delay: 150.ms).fadeIn(duration: 400.ms),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ─── Sport filter chips ──────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 20, 0, 0),
              child: SizedBox(
                height: 42,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: _sports.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    final sport = _sports[i];
                    final selected = _selectedSport == sport;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedSport = sport),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : AppColors.bgCard,
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(
                            color: selected ? AppColors.primary : AppColors.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (sport != 'All') ...[
                              Text(
                                AppConstants.sportEmojis[sport] ?? '🏃',
                                style: const TextStyle(fontSize: 13),
                              ),
                              const SizedBox(width: 6),
                            ],
                            Text(
                              sport,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                color: selected ? AppColors.textInverse : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ).animate(delay: 200.ms).fadeIn(duration: 400.ms),
          ),

          // ─── Featured heading ────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Featured Turfs',
                    style: TextStyle(fontFamily: 'Poppins', fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  GestureDetector(
                    onTap: () => context.push(AppRoutes.search),
                    child: const Text(
                      'View All',
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ─── Featured horizontal scroll ──────────────────────────────
          SliverToBoxAdapter(
            child: SizedBox(
              height: 260,
              child: turfsAsync.when(
                data: (turfs) {
                  final featured = turfs.where((t) => t.isFeatured).toList();
                  if (featured.isEmpty) return const Center(child: Text('No featured turfs', style: TextStyle(color: AppColors.textSecondary)));
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    itemCount: featured.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 14),
                    itemBuilder: (context, i) => _FeaturedTurfCard(turf: featured[i]),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const Center(child: Text('Error loading featured turfs', style: TextStyle(color: AppColors.error))),
              ),
            ),
          ),

          // ─── Nearby heading ──────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 4),
              child: const Text(
                'Near You',
                style: TextStyle(fontFamily: 'Poppins', fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
            ),
          ),

          // ─── Turf list ───────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
            sliver: turfsAsync.when(
              data: (turfs) {
                final filtered = _getFiltered(turfs);
                if (filtered.isEmpty) return const SliverToBoxAdapter(child: Center(child: Text('No turfs found', style: TextStyle(color: AppColors.textSecondary))));
                return SliverList.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, i) => TurfListCard(turf: filtered[i]),
                );
              },
              loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
              error: (_, __) => const SliverToBoxAdapter(child: Center(child: Text('Error loading turfs', style: TextStyle(color: AppColors.error)))),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────── Featured Turf Card ─────────────────────────────────
class _FeaturedTurfCard extends StatelessWidget {
  final TurfModel turf;
  const _FeaturedTurfCard({required this.turf});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/turf/${turf.id}'),
      child: Container(
        width: 220,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColors.bgCard,
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Image
            Positioned.fill(
              child: Image.network(
                turf.primaryImage,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.bgCardElevated,
                  child: const Center(
                    child: Icon(Icons.sports_soccer_rounded, size: 48, color: AppColors.textDisabled),
                  ),
                ),
              ),
            ),

            // Gradient overlay
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xE5080C10)],
                    stops: [0.4, 1.0],
                  ),
                ),
              ),
            ),

            // Featured badge
            Positioned(
              top: 12, left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.primary, AppColors.accent]),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: const Text(
                  '⭐ Featured',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textInverse),
                ),
              ),
            ),

            // Content at bottom
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      turf.name,
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded, size: 11, color: AppColors.textSecondary),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            turf.city,
                            style: const TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.star_rounded, size: 13, color: AppColors.warning),
                            const SizedBox(width: 3),
                            Text(
                              turf.rating.toStringAsFixed(1),
                              style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                            ),
                          ],
                        ),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '₹${turf.effectivePrice.toInt()}',
                                style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.primary),
                              ),
                              const TextSpan(
                                text: '/hr',
                                style: TextStyle(fontFamily: 'Poppins', fontSize: 10, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}



