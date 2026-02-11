import '../config/supabase.dart';
import '../models/boost_model.dart';
import '../models/promotion_model.dart';

class PaymentService {
  final _client = SupabaseConfig.client;

  /// Créer un boost pour un hôtel
  Future<BoostModel> createBoost({
    required String hotelId,
    required int amount,
    required int durationDays,
  }) async {
    final dailyBudget = amount / durationDays;
    final now = DateTime.now();
    final endDate = now.add(Duration(days: durationDays));

    // Désactiver les anciens boosts
    await _client
        .from('boosts')
        .update({'is_active': false})
        .eq('hotel_id', hotelId)
        .eq('is_active', true);

    final data = await _client.from('boosts').insert({
      'hotel_id': hotelId,
      'total_amount': amount,
      'remaining_amount': amount,
      'duration_days': durationDays,
      'remaining_days': durationDays,
      'daily_budget': dailyBudget,
      'start_date': now.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'is_active': true,
    }).select().single();

    // Enregistrer le paiement
    await _client.from('payments').insert({
      'user_id': _client.auth.currentUser!.id,
      'hotel_id': hotelId,
      'type': 'boost',
      'amount': amount,
      'status': 'completed',
      'payment_method': 'wave',
      'created_at': now.toIso8601String(),
    });

    return BoostModel.fromJson(data);
  }

  /// Augmenter un boost existant
  Future<BoostModel> increaseBoost({
    required String boostId,
    required int additionalAmount,
    required int newDurationDays,
  }) async {
    final existing = await _client
        .from('boosts')
        .select()
        .eq('id', boostId)
        .single();

    final newRemaining = (existing['remaining_amount'] as int) + additionalAmount;
    final newDailyBudget = newRemaining / newDurationDays;
    final newEndDate = DateTime.now().add(Duration(days: newDurationDays));

    final data = await _client.from('boosts').update({
      'remaining_amount': newRemaining,
      'remaining_days': newDurationDays,
      'daily_budget': newDailyBudget,
      'end_date': newEndDate.toIso8601String(),
    }).eq('id', boostId).select().single();

    await _client.from('payments').insert({
      'user_id': _client.auth.currentUser!.id,
      'hotel_id': existing['hotel_id'],
      'type': 'boost_increase',
      'amount': additionalAmount,
      'status': 'completed',
      'payment_method': 'wave',
      'created_at': DateTime.now().toIso8601String(),
    });

    return BoostModel.fromJson(data);
  }

  /// Obtenir le boost actif d'un hôtel
  Future<BoostModel?> getActiveBoost(String hotelId) async {
    final data = await _client
        .from('boosts')
        .select()
        .eq('hotel_id', hotelId)
        .eq('is_active', true)
        .maybeSingle();

    if (data == null) return null;
    return BoostModel.fromJson(data);
  }

  /// Créer une promotion last minute
  Future<PromotionModel> createPromotion({
    required String hotelId,
    required String roomId,
    required int originalPrice,
    required int promoPrice,
    required int durationHours,
  }) async {
    final discountPercent = ((originalPrice - promoPrice) / originalPrice * 100).round();
    final commissionAmount = (promoPrice * 0.10).round(); // 10% commission
    final now = DateTime.now();
    final expiresAt = now.add(Duration(hours: durationHours));

    final data = await _client.from('promotions').insert({
      'hotel_id': hotelId,
      'room_id': roomId,
      'original_price': originalPrice,
      'promo_price': promoPrice,
      'discount_percent': discountPercent,
      'commission_amount': commissionAmount,
      'starts_at': now.toIso8601String(),
      'expires_at': expiresAt.toIso8601String(),
      'is_active': true,
    }).select().single();

    return PromotionModel.fromJson(data);
  }

  /// Obtenir les promotions actives
  Future<List<PromotionModel>> getActivePromotions({String? city}) async {
    var request = _client
        .from('promotions')
        .select('*, hotels(name, city, photos), rooms(name)')
        .eq('is_active', true)
        .gte('expires_at', DateTime.now().toIso8601String());

    if (city != null) {
      request = request.eq('hotels.city', city);
    }

    final data = await request.order('expires_at');
    return (data as List).map((json) => PromotionModel.fromJson(json)).toList();
  }
}
