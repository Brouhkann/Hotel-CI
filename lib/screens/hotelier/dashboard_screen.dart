import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hotel_ci/config/colors.dart';
import 'package:hotel_ci/providers/auth_provider.dart';
import 'package:hotel_ci/providers/hotels_provider.dart';
import 'package:hotel_ci/providers/boost_provider.dart';
import 'package:hotel_ci/utils/formatters.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return userAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Erreur: $e')),
      data: (user) {
        if (user == null) return const SizedBox();
        final hotelsAsync = ref.watch(myHotelsProvider(user.id));

        return SafeArea(
          child: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(
                              fontSize: 28, fontWeight: FontWeight.w800),
                          children: [
                            TextSpan(
                                text: 'Hotel',
                                style: TextStyle(color: AppColors.primary)),
                            TextSpan(
                                text: 'CI',
                                style: TextStyle(color: AppColors.accent)),
                            TextSpan(
                                text: ' Pro',
                                style: TextStyle(
                                    color: AppColors.accent, fontSize: 16)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Bonjour, ${user.name}',
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Hotels list
              hotelsAsync.when(
                loading: () => const SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => SliverToBoxAdapter(
                  child: Center(child: Text('Erreur: $e')),
                ),
                data: (hotels) {
                  if (hotels.isEmpty) {
                    return SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          children: [
                            const Icon(Icons.add_business,
                                size: 64, color: AppColors.outline),
                            const SizedBox(height: 12),
                            const Text(
                              'Aucun hôtel enregistré',
                              style:
                                  TextStyle(color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () =>
                                  context.push('/hotelier/hotel/new'),
                              icon: const Icon(Icons.add),
                              label: const Text('Ajouter un hôtel'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) {
                        final hotel = hotels[i];
                        final boostAsync =
                            ref.watch(activeBoostProvider(hotel.id));
                        final statsAsync =
                            ref.watch(hotelStatsProvider(hotel.id));

                        return Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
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
                                              color:
                                                  AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    boostAsync.when(
                                      loading: () => const SizedBox(),
                                      error: (_, __) => const SizedBox(),
                                      data: (boost) => boost != null
                                          ? Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4),
                                              decoration: BoxDecoration(
                                                color: AppColors.accent,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        20),
                                              ),
                                              child: Text(
                                                '${Formatters.priceShort(boost.dailyBudget.toInt())}/j',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                  fontWeight:
                                                      FontWeight.w600,
                                                ),
                                              ),
                                            )
                                          : const SizedBox(),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),

                                // Mini stats
                                statsAsync.when(
                                  loading: () => const SizedBox(),
                                  error: (_, __) => const SizedBox(),
                                  data: (stats) => Row(
                                    children: [
                                      _MiniStat(
                                        icon: Icons.visibility,
                                        value: '${stats['views']}',
                                        label: 'vues',
                                      ),
                                      const SizedBox(width: 16),
                                      _MiniStat(
                                        icon: Icons.touch_app,
                                        value: '${stats['clicks']}',
                                        label: 'clics',
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Actions
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    _ActionChip(
                                      icon: Icons.edit,
                                      label: 'Modifier',
                                      onTap: () => context.push(
                                          '/hotelier/hotel/${hotel.id}'),
                                    ),
                                    _ActionChip(
                                      icon: Icons.bed,
                                      label: 'Chambres',
                                      onTap: () => context.push(
                                          '/hotelier/hotel/${hotel.id}/rooms'),
                                    ),
                                    _ActionChip(
                                      icon: Icons.rocket_launch,
                                      label: 'Boost',
                                      color: AppColors.accent,
                                      onTap: () => context.push(
                                          '/hotelier/hotel/${hotel.id}/boost'),
                                    ),
                                    _ActionChip(
                                      icon: Icons.local_fire_department,
                                      label: 'Promo',
                                      color: AppColors.lastMinute,
                                      onTap: () => context.push(
                                          '/hotelier/hotel/${hotel.id}/promo'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      childCount: hotels.length,
                    ),
                  );
                },
              ),

              // Add button
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: OutlinedButton.icon(
                    onPressed: () => context.push('/hotelier/hotel/new'),
                    icon: const Icon(Icons.add),
                    label: const Text('Ajouter un hôtel'),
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

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _MiniStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          '$value $label',
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _ActionChip({
    required this.icon,
    required this.label,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return ActionChip(
      avatar: Icon(icon, size: 16, color: c),
      label: Text(label, style: TextStyle(color: c, fontSize: 12)),
      onPressed: onTap,
      backgroundColor: c.withValues(alpha: 0.08),
      side: BorderSide.none,
    );
  }
}
