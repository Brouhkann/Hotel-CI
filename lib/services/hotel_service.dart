import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase.dart';
import '../models/hotel_model.dart';
import '../models/room_model.dart';

class HotelService {
  final _client = SupabaseConfig.client;

  /// Recherche hôtels par ville, triés par daily_budget (boost) DESC
  Future<List<HotelModel>> searchHotels({
    String? city,
    String? query,
    int? maxPrice,
    List<String>? amenities,
  }) async {
    var request = _client
        .from('hotels')
        .select('*, rooms(price), boosts(daily_budget, is_active), promotions(id, is_active)');

    if (city != null && city.isNotEmpty) {
      request = request.eq('city', city);
    }
    if (query != null && query.isNotEmpty) {
      request = request.ilike('name', '%$query%');
    }

    request = request.eq('is_active', true);

    final data = await request;

    List<HotelModel> hotels = (data as List).map((json) {
      final rooms = (json['rooms'] as List?) ?? [];
      final boosts = (json['boosts'] as List?) ?? [];
      final promos = (json['promotions'] as List?) ?? [];

      final prices = rooms.map((r) => r['price'] as int).toList();
      final minPrice = prices.isEmpty ? null : prices.reduce((a, b) => a < b ? a : b);

      final activeBoost = boosts.where((b) => b['is_active'] == true).toList();
      final dailyBudget = activeBoost.isNotEmpty
          ? (activeBoost.first['daily_budget'] as num).toDouble()
          : 0.0;

      final hasPromo = promos.any((p) => p['is_active'] == true);

      final hotelJson = Map<String, dynamic>.from(json);
      hotelJson.remove('rooms');
      hotelJson.remove('boosts');
      hotelJson.remove('promotions');
      hotelJson['min_price'] = minPrice;
      hotelJson['daily_budget'] = dailyBudget;
      hotelJson['has_boosted'] = activeBoost.isNotEmpty;
      hotelJson['has_promo'] = hasPromo;

      return HotelModel.fromJson(hotelJson);
    }).toList();

    // Filtrer par prix max
    if (maxPrice != null) {
      hotels = hotels.where((h) => h.minPrice != null && h.minPrice! <= maxPrice).toList();
    }

    // Filtrer par équipements
    if (amenities != null && amenities.isNotEmpty) {
      hotels = hotels.where((h) =>
          amenities.every((a) => h.amenities.contains(a))).toList();
    }

    // Trier : boosted en premier par daily_budget DESC, puis les autres
    hotels.sort((a, b) {
      if (a.hasBoosted && !b.hasBoosted) return -1;
      if (!a.hasBoosted && b.hasBoosted) return 1;
      return (b.dailyBudget ?? 0).compareTo(a.dailyBudget ?? 0);
    });

    return hotels;
  }

  Future<HotelModel> getHotel(String id) async {
    final data = await _client
        .from('hotels')
        .select()
        .eq('id', id)
        .single();

    return HotelModel.fromJson(data);
  }

  Future<List<RoomModel>> getHotelRooms(String hotelId) async {
    final data = await _client
        .from('rooms')
        .select()
        .eq('hotel_id', hotelId)
        .order('price');

    return (data as List).map((json) => RoomModel.fromJson(json)).toList();
  }

  /// Hôtels gérés par l'hôtelier connecté
  Future<List<HotelModel>> getMyHotels(String ownerId) async {
    final data = await _client
        .from('hotels')
        .select()
        .eq('owner_id', ownerId)
        .order('created_at', ascending: false);

    return (data as List).map((json) => HotelModel.fromJson(json)).toList();
  }

  Future<HotelModel> createHotel(Map<String, dynamic> hotelData) async {
    final data = await _client
        .from('hotels')
        .insert(hotelData)
        .select()
        .single();

    return HotelModel.fromJson(data);
  }

  Future<HotelModel> updateHotel(String id, Map<String, dynamic> updates) async {
    final data = await _client
        .from('hotels')
        .update(updates)
        .eq('id', id)
        .select()
        .single();

    return HotelModel.fromJson(data);
  }

  Future<void> deleteHotel(String id) async {
    await _client.from('hotels').delete().eq('id', id);
  }

  Future<RoomModel> createRoom(Map<String, dynamic> roomData) async {
    final data = await _client
        .from('rooms')
        .insert(roomData)
        .select()
        .single();

    return RoomModel.fromJson(data);
  }

  Future<RoomModel> updateRoom(String id, Map<String, dynamic> updates) async {
    final data = await _client
        .from('rooms')
        .update(updates)
        .eq('id', id)
        .select()
        .single();

    return RoomModel.fromJson(data);
  }

  Future<void> deleteRoom(String id) async {
    await _client.from('rooms').delete().eq('id', id);
  }

  /// Enregistrer une vue d'hôtel
  Future<void> trackView(String hotelId, String? userId) async {
    await _client.from('hotel_views').insert({
      'hotel_id': hotelId,
      'user_id': userId,
      'viewed_at': DateTime.now().toIso8601String(),
    });
  }

  /// Enregistrer un clic (téléphone, whatsapp, itinéraire)
  Future<void> trackClick(String hotelId, String? userId, String clickType) async {
    await _client.from('hotel_clicks').insert({
      'hotel_id': hotelId,
      'user_id': userId,
      'click_type': clickType,
      'clicked_at': DateTime.now().toIso8601String(),
    });
  }

  /// Stats pour hôtelier
  Future<Map<String, int>> getHotelStats(String hotelId) async {
    final views = await _client
        .from('hotel_views')
        .select()
        .eq('hotel_id', hotelId)
        .count(CountOption.exact);

    final clicks = await _client
        .from('hotel_clicks')
        .select()
        .eq('hotel_id', hotelId)
        .count(CountOption.exact);

    return {
      'views': views.count,
      'clicks': clicks.count,
    };
  }
}
