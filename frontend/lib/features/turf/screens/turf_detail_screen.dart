import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:turf_booking_app/core/constants/app_colors.dart';
import 'package:turf_booking_app/features/turf/providers/turf_provider.dart';
import 'package:turf_booking_app/core/constants/app_constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TurfDetailScreen extends ConsumerStatefulWidget {
  final String turfId;
  const TurfDetailScreen({super.key, required this.turfId});

  @override
  ConsumerState<TurfDetailScreen> createState() => _TurfDetailScreenState();
}

class _TurfDetailScreenState extends ConsumerState<TurfDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  int _imageIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final turfAsync = ref.watch(turfProvider(widget.turfId));

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: turfAsync.when(
        data: (turf) {
          if (turf == null) return const Center(child: Text('Turf not found'));
          return Stack(
            children: [
          CustomScrollView(
            slivers: [
              // ─── Image Gallery ────────────────────────────────────────
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 320,
                  child: Stack(
                    children: [
                      PageView.builder(
                        itemCount: turf.images.length,
                        onPageChanged: (i) => setState(() => _imageIndex = i),
                        itemBuilder: (ctx, i) => Image.network(
                          turf.images[i],
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: AppColors.bgCardElevated,
                            child: const Icon(Icons.sports_soccer_rounded, size: 80, color: AppColors.textDisabled),
                          ),
                        ),
                      ),

                      // Gradient
                      Positioned(
                        bottom: 0, left: 0, right: 0,
                        child: Container(
                          height: 120,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, AppColors.bgDark],
                            ),
                          ),
                        ),
                      ),

                      // Image dots
                      if (turf.images.length > 1)
                        Positioned(
                          bottom: 16,
                          left: 0, right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(turf.images.length, (i) => AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: _imageIndex == i ? 20 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: _imageIndex == i ? AppColors.primary : AppColors.textDisabled,
                                borderRadius: BorderRadius.circular(100),
                              ),
                            )),
                          ),
                        ),

                      // Back button
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  if (context.canPop()) {
                                    context.pop();
                                  } else {
                                    context.go('/');
                                  }
                                },
                                child: Container(
                                  width: 40, height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.bgDark.withOpacity(0.7),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary, size: 20),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => setState(() {}),
                                child: Container(
                                  width: 40, height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.bgDark.withOpacity(0.7),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    turf.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                    color: turf.isFavorite ? AppColors.error : AppColors.textPrimary,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ─── Title & Meta ─────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              turf.name,
                              style: const TextStyle(fontFamily: 'Poppins', fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary, height: 1.2),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: turf.isAvailable ? AppColors.success.withOpacity(0.12) : AppColors.error.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: turf.isAvailable ? AppColors.success : AppColors.error),
                            ),
                            child: Text(
                              turf.isAvailable ? '● Open' : '● Closed',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: turf.isAvailable ? AppColors.success : AppColors.error,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          const Icon(Icons.location_on_rounded, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              turf.address,
                              style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.textSecondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          TextButton(
                            onPressed: () {},
                            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                            child: const Text('Map', style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.accent)),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Rating & hours row
                      Row(
                        children: [
                          RatingBarIndicator(
                            rating: turf.rating,
                            itemBuilder: (ctx, _) => const Icon(Icons.star_rounded, color: AppColors.warning),
                            itemCount: 5,
                            itemSize: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${turf.rating} (${turf.reviewCount} reviews)',
                            style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.textSecondary),
                          ),
                          const Spacer(),
                          const Icon(Icons.access_time_rounded, size: 13, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            '${turf.openTime} – ${turf.closeTime}',
                            style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Price row
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.bgCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Price per hour', style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.textSecondary)),
                                Row(
                                  children: [
                                    if (turf.hasDiscount) ...[
                                      Text(
                                        '₹${turf.pricePerHour.toInt()}',
                                        style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.textDisabled, decoration: TextDecoration.lineThrough),
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                    Text(
                                      '₹${turf.effectivePrice.toInt()}',
                                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.primary),
                                    ),
                                    const Text('/hr', style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.textSecondary)),
                                  ],
                                ),
                              ],
                            ),
                            if (turf.hasDiscount)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.success.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${((1 - turf.effectivePrice / turf.pricePerHour) * 100).toInt()}% OFF',
                                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.success),
                                ),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // ─── Tab Bar ──────────────────────────────────────────────
              SliverToBoxAdapter(
                child: TabBar(
                  controller: _tabCtrl,
                  tabs: const [Tab(text: 'Overview'), Tab(text: 'Amenities'), Tab(text: 'Reviews')],
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                ),
              ),

              // ─── Tab Content ──────────────────────────────────────────
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 320,
                  child: TabBarView(
                    controller: _tabCtrl,
                    children: [
                      _OverviewTab(turf: _turf),
                      _AmenitiesTab(turf: _turf),
                      _ReviewsTab(turf: _turf),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),

          // ─── Book Now Button ──────────────────────────────────────────
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                border: const Border(top: BorderSide(color: AppColors.border)),
              ),
              child: ElevatedButton(
                onPressed: () => context.push('/turf/${turf.id}/slots'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textInverse,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 18),
                    SizedBox(width: 8),
                    Text('Book a Slot', style: TextStyle(fontFamily: 'Poppins', fontSize: 17, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final TurfModel turf;
  const _OverviewTab({required this.turf});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('About', style: TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text(turf.description, style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.textSecondary, height: 1.6)),
          const SizedBox(height: 16),
          const Text('Sports Available', style: TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: turf.sports.map((s) => Chip(
              label: Text('${AppConstants.sportEmojis[s] ?? ''} $s', style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              backgroundColor: AppColors.bgCardElevated,
              side: const BorderSide(color: AppColors.border),
            )).toList(),
          ),
        ],
      ),
    );
  }
}

class _AmenitiesTab extends StatelessWidget {
  final TurfModel turf;
  const _AmenitiesTab({required this.turf});

  @override
  Widget build(BuildContext context) {
    return turf.amenities.isEmpty
        ? const Center(child: Text('No amenities listed', style: TextStyle(fontFamily: 'Poppins', color: AppColors.textSecondary)))
        : GridView.builder(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 3.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: turf.amenities.length,
            itemBuilder: (ctx, i) {
              final a = turf.amenities[i];
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Text(a.icon, style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(a.name, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              );
            },
          );
  }
}

class _ReviewsTab extends StatelessWidget {
  final TurfModel turf;
  const _ReviewsTab({required this.turf});

  static final _sampleReviews = [
    _ReviewItem(name: 'Alex M.', rating: 5.0, comment: 'Fantastic turf! Great flood lights and well-maintained grass.', time: '2 days ago'),
    _ReviewItem(name: 'Priya S.', rating: 4.5, comment: 'Very clean facilities and friendly staff. Will book again!', time: '1 week ago'),
    _ReviewItem(name: 'Rohit K.', rating: 4.8, comment: 'Perfect for our weekend football sessions. Highly recommend!', time: '2 weeks ago'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      itemCount: _sampleReviews.length,
      itemBuilder: (ctx, i) {
        final r = _sampleReviews[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.primary.withOpacity(0.2),
                    child: Text(r.name[0], style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, color: AppColors.primary)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.name, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                        Text(r.time, style: const TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.textDisabled)),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 13, color: AppColors.warning),
                      const SizedBox(width: 2),
                      Text(r.rating.toStringAsFixed(1), style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(r.comment, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
            ],
          ),
        );
      },
    );
  }
}

class _ReviewItem {
  final String name;
  final double rating;
  final String comment;
  final String time;
  const _ReviewItem({required this.name, required this.rating, required this.comment, required this.time});
}

