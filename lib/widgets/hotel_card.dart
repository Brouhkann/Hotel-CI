import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:hotel_ci/config/colors.dart';
import 'package:hotel_ci/models/hotel_model.dart';
import 'package:hotel_ci/utils/formatters.dart';
import 'package:hotel_ci/widgets/boost_badge.dart';
import 'package:hotel_ci/widgets/promo_badge.dart';

class HotelCard extends StatelessWidget {
  final HotelModel hotel;

  const HotelCard({super.key, required this.hotel});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: () => context.push('/hotel/${hotel.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                  child: hotel.photos.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: hotel.photos.first,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            height: 180,
                            color: AppColors.outline,
                            child: const Center(
                                child: Icon(Icons.hotel, size: 48,
                                    color: AppColors.textSecondary)),
                          ),
                          errorWidget: (_, __, ___) => Container(
                            height: 180,
                            color: AppColors.outline,
                            child: const Center(
                                child: Icon(Icons.hotel, size: 48,
                                    color: AppColors.textSecondary)),
                          ),
                        )
                      : Container(
                          height: 180,
                          color: AppColors.outline,
                          child: const Center(
                              child: Icon(Icons.hotel, size: 48,
                                  color: AppColors.textSecondary)),
                        ),
                ),
                // Badges
                if (hotel.hasBoosted)
                  const Positioned(
                    top: 8,
                    left: 8,
                    child: BoostBadge(),
                  ),
                if (hotel.hasPromo)
                  const Positioned(
                    top: 8,
                    right: 8,
                    child: PromoBadge(),
                  ),
              ],
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hotel.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        hotel.city,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (hotel.minPrice != null)
                    Text.rich(
                      TextSpan(
                        text: 'À partir de ',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                        children: [
                          TextSpan(
                            text: Formatters.price(hotel.minPrice!.toInt()),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
