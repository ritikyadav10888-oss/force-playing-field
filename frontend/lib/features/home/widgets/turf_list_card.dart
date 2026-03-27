import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:turf_booking_app/core/constants/app_colors.dart';
import 'package:turf_booking_app/core/constants/app_constants.dart';
import 'package:turf_booking_app/shared/models/turf_model.dart';

class TurfListCard extends StatefulWidget {
  final TurfModel turf;
  const TurfListCard({super.key, required this.turf});

  @override
  State<TurfListCard> createState() => _TurfListCardState();
}

class _TurfListCardState extends State<TurfListCard> {
  late bool _fav;

  @override
  void initState() {
    super.initState();
    _fav = widget.turf.isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    final turf = widget.turf;
    return GestureDetector(
      onTap: () => context.push('/turf/${turf.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                bottomLeft: Radius.circular(18),
              ),
              child: SizedBox(
                width: 110,
                height: 110,
                child: Image.network(
                  turf.primaryImage,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.bgCardElevated,
                    child: const Icon(Icons.sports_soccer_rounded, size: 36, color: AppColors.textDisabled),
                  ),
                ),
              ),
            ),

            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            turf.name,
                            style: const TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _fav = !_fav),
                          child: Icon(
                            _fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            size: 18,
                            color: _fav ? AppColors.error : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded, size: 12, color: AppColors.textSecondary),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            turf.address,
                            style: const TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Sport chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: turf.sports.take(3).map((s) => Container(
                          margin: const EdgeInsets.only(right: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.bgCardElevated,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            '${AppConstants.sportEmojis[s] ?? ''} $s',
                            style: const TextStyle(fontFamily: 'Poppins', fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
                          ),
                        )).toList(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(Icons.star_rounded, size: 13, color: AppColors.warning),
                              const SizedBox(width: 3),
                              Flexible(
                                child: Text(
                                  '${turf.rating} (${turf.reviewCount})',
                                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        RichText(
                          textAlign: TextAlign.end,
                          text: TextSpan(
                            children: [
                              if (turf.hasDiscount) ...[
                                TextSpan(
                                  text: '₹${turf.pricePerHour.toInt()} ',
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 11,
                                    color: AppColors.textDisabled,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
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
