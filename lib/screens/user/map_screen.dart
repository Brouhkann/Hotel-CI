import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hotel_ci/config/colors.dart';
import 'package:hotel_ci/providers/hotels_provider.dart';
import 'package:hotel_ci/providers/search_provider.dart';
import 'package:hotel_ci/models/hotel_model.dart';
import 'package:hotel_ci/utils/formatters.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  GoogleMapController? _mapController;
  HotelModel? _selectedHotel;

  // Default: Abidjan center
  static const _defaultPosition = LatLng(5.3600, -4.0083);

  @override
  Widget build(BuildContext context) {
    final city = ref.watch(selectedCityProvider);
    final hotels = ref.watch(hotelsProvider(HotelSearchParams(city: city)));

    return Stack(
      children: [
        hotels.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Erreur: $e')),
          data: (list) {
            final markers = list
                .where((h) => h.latitude != null && h.longitude != null)
                .map((h) => Marker(
                      markerId: MarkerId(h.id),
                      position: LatLng(h.latitude!, h.longitude!),
                      infoWindow: InfoWindow(title: h.name),
                      icon: h.hasBoosted
                          ? BitmapDescriptor.defaultMarkerWithHue(
                              BitmapDescriptor.hueOrange)
                          : BitmapDescriptor.defaultMarkerWithHue(
                              BitmapDescriptor.hueViolet),
                      onTap: () => setState(() => _selectedHotel = h),
                    ))
                .toSet();

            return GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: _defaultPosition,
                zoom: 12,
              ),
              markers: markers,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              onMapCreated: (c) => _mapController = c,
              onTap: (_) => setState(() => _selectedHotel = null),
            );
          },
        ),

        // Search bar overlay
        Positioned(
          top: MediaQuery.paddingOf(context).top + 8,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.map, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  city ?? 'Tous les hôtels',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
          ),
        ),

        // My location button
        Positioned(
          bottom: _selectedHotel != null ? 180 : 16,
          right: 16,
          child: FloatingActionButton.small(
            heroTag: 'location',
            backgroundColor: AppColors.surface,
            onPressed: () async {
              // Center on default
              _mapController?.animateCamera(
                CameraUpdate.newLatLng(_defaultPosition),
              );
            },
            child: const Icon(Icons.my_location, color: AppColors.primary),
          ),
        ),

        // Selected hotel bottom sheet
        if (_selectedHotel != null)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: GestureDetector(
              onTap: () => context.push('/hotel/${_selectedHotel!.id}'),
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.hotel, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _selectedHotel!.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                          Text(
                            _selectedHotel!.city,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (_selectedHotel!.minPrice != null)
                            Text(
                              'À partir de ${Formatters.price(_selectedHotel!.minPrice!.toInt())}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right,
                        color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
