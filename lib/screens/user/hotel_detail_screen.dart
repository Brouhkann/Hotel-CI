import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hotel_ci/config/colors.dart';
import 'package:hotel_ci/providers/hotels_provider.dart';
import 'package:hotel_ci/providers/auth_provider.dart';
import 'package:hotel_ci/widgets/photo_carousel.dart';
import 'package:hotel_ci/widgets/room_card.dart';
import 'package:hotel_ci/widgets/amenity_chip.dart';
import 'package:hotel_ci/widgets/boost_badge.dart';
import 'package:hotel_ci/widgets/promo_badge.dart';

class HotelDetailScreen extends ConsumerStatefulWidget {
  final String hotelId;

  const HotelDetailScreen({super.key, required this.hotelId});

  @override
  ConsumerState<HotelDetailScreen> createState() => _HotelDetailScreenState();
}

class _HotelDetailScreenState extends ConsumerState<HotelDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Track view
    final userId = ref.read(authServiceProvider).currentUser?.id;
    ref.read(hotelServiceProvider).trackView(widget.hotelId, userId);
  }

  void _call(String phone) {
    final userId = ref.read(authServiceProvider).currentUser?.id;
    ref.read(hotelServiceProvider).trackClick(widget.hotelId, userId, 'phone');
    launchUrl(Uri.parse('tel:$phone'));
  }

  void _whatsapp(String number) {
    final userId = ref.read(authServiceProvider).currentUser?.id;
    ref.read(hotelServiceProvider).trackClick(widget.hotelId, userId, 'whatsapp');
    launchUrl(Uri.parse('https://wa.me/$number'));
  }

  void _directions(double lat, double lng) {
    final userId = ref.read(authServiceProvider).currentUser?.id;
    ref.read(hotelServiceProvider).trackClick(widget.hotelId, userId, 'directions');
    launchUrl(Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng'));
  }

  @override
  Widget build(BuildContext context) {
    final hotel = ref.watch(hotelDetailProvider(widget.hotelId));
    final rooms = ref.watch(hotelRoomsProvider(widget.hotelId));

    return Scaffold(
      body: hotel.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
        data: (h) => CustomScrollView(
          slivers: [
            // Photos
            SliverToBoxAdapter(
              child: Stack(
                children: [
                  PhotoCarousel(urls: h.photos, height: 300),
                  Positioned(
                    top: MediaQuery.paddingOf(context).top + 8,
                    left: 8,
                    child: CircleAvatar(
                      backgroundColor: Colors.black38,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => context.pop(),
                      ),
                    ),
                  ),
                  Positioned(
                    top: MediaQuery.paddingOf(context).top + 8,
                    right: 8,
                    child: CircleAvatar(
                      backgroundColor: Colors.black38,
                      child: IconButton(
                        icon: const Icon(Icons.share, color: Colors.white),
                        onPressed: () {},
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Info
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badges
                    Row(
                      children: [
                        if (h.hasBoosted) ...[
                          const BoostBadge(),
                          const SizedBox(width: 8),
                        ],
                        if (h.hasPromo) const PromoBadge(),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Name
                    Text(
                      h.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            size: 16, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${h.address}, ${h.city}',
                            style: const TextStyle(
                                color: AppColors.textSecondary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Description
                    if (h.description != null && h.description!.isNotEmpty) ...[
                      const Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        h.description!,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Amenities
                    if (h.amenities.isNotEmpty) ...[
                      const Text(
                        'Équipements',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            h.amenities.map((a) => AmenityChip(name: a)).toList(),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Rooms
                    const Text(
                      'Chambres',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),

            // Rooms list
            rooms.when(
              loading: () => const SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: Text('Erreur: $e'),
              ),
              data: (roomList) => SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => RoomCard(room: roomList[i]),
                    childCount: roomList.length,
                  ),
                ),
              ),
            ),

            // Map
            if (h.latitude != null && h.longitude != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Localisation',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: SizedBox(
                          height: 200,
                          child: GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: LatLng(h.latitude!, h.longitude!),
                              zoom: 15,
                            ),
                            markers: {
                              Marker(
                                markerId: const MarkerId('hotel'),
                                position: LatLng(h.latitude!, h.longitude!),
                                infoWindow: InfoWindow(title: h.name),
                              ),
                            },
                            zoomControlsEnabled: false,
                            myLocationButtonEnabled: false,
                            liteModeEnabled: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Contact buttons
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Contact',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (h.phone != null)
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _call(h.phone!),
                              icon: const Icon(Icons.phone),
                              label: const Text('Appeler'),
                            ),
                          ),
                        if (h.phone != null && h.whatsapp != null)
                          const SizedBox(width: 8),
                        if (h.whatsapp != null)
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _whatsapp(h.whatsapp!),
                              icon: const Icon(Icons.chat),
                              label: const Text('WhatsApp'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF25D366),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (h.latitude != null && h.longitude != null)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _directions(h.latitude!, h.longitude!),
                          icon: const Icon(Icons.directions),
                          label: const Text('Itinéraire'),
                        ),
                      ),
                    const SizedBox(height: 32),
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
