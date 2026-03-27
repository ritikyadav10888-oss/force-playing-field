import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:turf_booking_app/core/constants/app_colors.dart';
import 'package:turf_booking_app/core/constants/app_constants.dart';
import 'package:turf_booking_app/shared/models/turf_model.dart';
import 'package:turf_booking_app/shared/data/mock_data.dart';
import 'package:turf_booking_app/features/home/widgets/turf_list_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _selectedSport = 'All';
  double _maxPrice = 3000;
  double _minRating = 0;

  List<TurfModel> get _results {
    return mockTurfs.where((t) {
      final q = _query.toLowerCase();
      final matchQuery = q.isEmpty ||
          t.name.toLowerCase().contains(q) ||
          t.address.toLowerCase().contains(q) ||
          t.sports.any((s) => s.toLowerCase().contains(q));
      final matchSport = _selectedSport == 'All' || t.sports.contains(_selectedSport);
      final matchPrice = t.effectivePrice <= _maxPrice;
      final matchRating = t.rating >= _minRating;
      return matchQuery && matchSport && matchPrice && matchRating;
    }).toList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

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
        title: const Text('Search Turfs'),
        actions: [
          TextButton(
            onPressed: () => _showFilters(context),
            child: const Text('Filters', style: TextStyle(fontFamily: 'Poppins', color: AppColors.primary, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: TextField(
              controller: _searchCtrl,
              autofocus: true,
              style: const TextStyle(fontFamily: 'Poppins', color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search by name, sport, area...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? GestureDetector(
                        onTap: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                        child: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ).animate().fadeIn(duration: 300.ms),

          // Sport filter
          SizedBox(
            height: 38,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              children: ['All', ...AppConstants.sports].map((sport) {
                final sel = _selectedSport == sport;
                return GestureDetector(
                  onTap: () => setState(() => _selectedSport = sport),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.primary : AppColors.bgCard,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: sel ? AppColors.primary : AppColors.border),
                    ),
                    child: Text(
                      sport == 'All' ? '🏃 All' : '${AppConstants.sportEmojis[sport] ?? ''} $sport',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                        color: sel ? AppColors.textInverse : AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 16),

          // Result count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  '${_results.length} turfs found',
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Results
          Expanded(
            child: _results.isEmpty
                ? _EmptyState()
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _results.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) => TurfListCard(turf: _results[i]),
                  ),
          ),
        ],
      ),
    );
  }

  void _showFilters(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setS) => Container(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              const Text('Filter Turfs', style: TextStyle(fontFamily: 'Poppins', fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 24),
              const Text('Max Price: ', style: TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.textSecondary)),
              Text('₹${_maxPrice.toInt()}/hr', style: const TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary)),
              Slider(
                value: _maxPrice,
                min: 200,
                max: 5000,
                divisions: 48,
                onChanged: (v) => setS(() => _maxPrice = v),
              ),
              const SizedBox(height: 8),
              Text('Min Rating: ${_minRating.toStringAsFixed(1)} ⭐', style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.textSecondary)),
              Slider(
                value: _minRating,
                min: 0,
                max: 5,
                divisions: 10,
                onChanged: (v) => setS(() => _minRating = v),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {});
                    Navigator.pop(context);
                  },
                  child: const Text('Apply Filters'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🔍', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          const Text('No turfs found', style: TextStyle(fontFamily: 'Poppins', fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          const Text('Try different search terms\nor adjust your filters', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

