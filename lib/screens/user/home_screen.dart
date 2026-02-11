import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hotel_ci/config/colors.dart';
import 'package:hotel_ci/config/constants.dart';
import 'package:hotel_ci/providers/hotels_provider.dart';
import 'package:hotel_ci/providers/search_provider.dart';
import 'package:hotel_ci/widgets/hotel_card.dart';
import 'package:hotel_ci/widgets/search_bar.dart';
import 'package:hotel_ci/widgets/filter_sheet.dart';
import 'package:hotel_ci/widgets/skeleton_loader.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  void _openFilters() {
    final city = ref.read(selectedCityProvider);
    final maxPrice = ref.read(maxPriceProvider);
    final amenities = ref.read(selectedAmenitiesProvider);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FilterSheet(
        initialCity: city,
        initialMaxPrice: maxPrice,
        initialAmenities: amenities,
        onApply: (c, p, a) {
          ref.read(selectedCityProvider.notifier).state = c;
          ref.read(maxPriceProvider.notifier).state = p;
          ref.read(selectedAmenitiesProvider.notifier).state = a;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final city = ref.watch(selectedCityProvider);
    final query = ref.watch(searchQueryProvider);
    final maxPrice = ref.watch(maxPriceProvider);
    final amenities = ref.watch(selectedAmenitiesProvider);

    final hotels = ref.watch(hotelsProvider(HotelSearchParams(
      city: city,
      query: query.isEmpty ? null : query,
      maxPrice: maxPrice,
      amenities: amenities.isEmpty ? null : amenities,
    )));

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                    children: [
                      TextSpan(
                          text: 'Hotel',
                          style: TextStyle(color: AppColors.primary)),
                      TextSpan(
                          text: 'CI',
                          style: TextStyle(color: AppColors.accent)),
                    ],
                  ),
                ),
                const Spacer(),
                if (city != null)
                  Chip(
                    label: Text(city),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () =>
                        ref.read(selectedCityProvider.notifier).state = null,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: HotelSearchBar(
              onChanged: (v) =>
                  ref.read(searchQueryProvider.notifier).state = v,
              onFilterTap: _openFilters,
            ),
          ),
          const SizedBox(height: 12),

          // City chips
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: AppConstants.cities.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final c = AppConstants.cities[index];
                final selected = city == c;
                return ChoiceChip(
                  label: Text(c),
                  selected: selected,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textSecondary,
                    fontSize: 12,
                  ),
                  onSelected: (v) {
                    ref.read(selectedCityProvider.notifier).state =
                        v ? c : null;
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Hotels list
          Expanded(
            child: hotels.when(
              loading: () => const SkeletonLoader(),
              error: (e, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 48, color: AppColors.textSecondary),
                    const SizedBox(height: 8),
                    Text('Erreur: $e'),
                    TextButton(
                      onPressed: () => ref.invalidate(hotelsProvider),
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
              data: (list) {
                if (list.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.hotel_outlined,
                            size: 64, color: AppColors.outline),
                        SizedBox(height: 12),
                        Text(
                          'Aucun hôtel trouvé',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(hotelsProvider);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: list.length,
                    itemBuilder: (_, i) => HotelCard(hotel: list[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
