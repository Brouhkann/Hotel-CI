import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hotel_ci/config/colors.dart';
import 'package:hotel_ci/providers/auth_provider.dart';
import 'package:hotel_ci/providers/hotels_provider.dart';
import 'package:hotel_ci/providers/boost_provider.dart';
import 'package:hotel_ci/widgets/stat_card.dart';
import 'package:hotel_ci/utils/formatters.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return SafeArea(
      child: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
        data: (user) {
          if (user == null) return const SizedBox();
          final hotelsAsync = ref.watch(myHotelsProvider(user.id));

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Statistiques',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 16),

                hotelsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Text('Erreur: $e'),
                  data: (hotels) {
                    if (hotels.isEmpty) {
                      return const Center(
                        child: Text(
                          'Aucun hôtel enregistré',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      );
                    }

                    return Column(
                      children: hotels.map((hotel) {
                        final statsAsync =
                            ref.watch(hotelStatsProvider(hotel.id));
                        final boostAsync =
                            ref.watch(activeBoostProvider(hotel.id));

                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hotel.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.text,
                                  ),
                                ),
                                Text(
                                  hotel.city,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 12),

                                statsAsync.when(
                                  loading: () => const SizedBox(
                                    height: 60,
                                    child: Center(
                                        child: CircularProgressIndicator()),
                                  ),
                                  error: (_, __) => const SizedBox(),
                                  data: (stats) => Row(
                                    children: [
                                      Expanded(
                                        child: StatCard(
                                          title: 'Vues',
                                          value: '${stats['views']}',
                                          icon: Icons.visibility,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: StatCard(
                                          title: 'Clics',
                                          value: '${stats['clicks']}',
                                          icon: Icons.touch_app,
                                          color: AppColors.accent,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                boostAsync.when(
                                  loading: () => const SizedBox(),
                                  error: (_, __) => const SizedBox(),
                                  data: (boost) {
                                    if (boost == null) {
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(top: 8),
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: AppColors.outline
                                                .withValues(alpha: 0.3),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: const Row(
                                            children: [
                                              Icon(Icons.rocket_launch,
                                                  size: 16,
                                                  color: AppColors
                                                      .textSecondary),
                                              SizedBox(width: 8),
                                              Text(
                                                'Pas de boost actif',
                                                style: TextStyle(
                                                  color: AppColors
                                                      .textSecondary,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }
                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(top: 8),
                                      child: Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: AppColors.accentLight,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                                Icons.rocket_launch,
                                                size: 16,
                                                color: AppColors.accent),
                                            const SizedBox(width: 8),
                                            Text(
                                              'Boost: ${Formatters.price(boost.dailyBudget.toInt())}/jour · ${boost.remainingDays}j restants',
                                              style: const TextStyle(
                                                color: AppColors.accent,
                                                fontWeight: FontWeight.w500,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
