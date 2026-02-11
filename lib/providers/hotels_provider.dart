import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/hotel_model.dart';
import '../models/room_model.dart';
import '../services/hotel_service.dart';

final hotelServiceProvider = Provider((ref) => HotelService());

final hotelsProvider = FutureProvider.family<List<HotelModel>, HotelSearchParams>((ref, params) async {
  final service = ref.watch(hotelServiceProvider);
  return service.searchHotels(
    city: params.city,
    query: params.query,
    maxPrice: params.maxPrice,
    amenities: params.amenities,
  );
});

final hotelDetailProvider = FutureProvider.family<HotelModel, String>((ref, id) async {
  final service = ref.watch(hotelServiceProvider);
  return service.getHotel(id);
});

final hotelRoomsProvider = FutureProvider.family<List<RoomModel>, String>((ref, hotelId) async {
  final service = ref.watch(hotelServiceProvider);
  return service.getHotelRooms(hotelId);
});

final myHotelsProvider = FutureProvider.family<List<HotelModel>, String>((ref, ownerId) async {
  final service = ref.watch(hotelServiceProvider);
  return service.getMyHotels(ownerId);
});

final hotelStatsProvider = FutureProvider.family<Map<String, int>, String>((ref, hotelId) async {
  final service = ref.watch(hotelServiceProvider);
  return service.getHotelStats(hotelId);
});

class HotelSearchParams {
  final String? city;
  final String? query;
  final int? maxPrice;
  final List<String>? amenities;

  const HotelSearchParams({
    this.city,
    this.query,
    this.maxPrice,
    this.amenities,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HotelSearchParams &&
          city == other.city &&
          query == other.query &&
          maxPrice == other.maxPrice &&
          _listEquals(amenities, other.amenities);

  @override
  int get hashCode => Object.hash(city, query, maxPrice, amenities?.join(','));

  static bool _listEquals(List<String>? a, List<String>? b) {
    if (a == null && b == null) return true;
    if (a == null || b == null) return false;
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
