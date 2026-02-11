import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/boost_model.dart';
import '../models/promotion_model.dart';
import '../services/payment_service.dart';

final paymentServiceProvider = Provider((ref) => PaymentService());

final activeBoostProvider = FutureProvider.family<BoostModel?, String>((ref, hotelId) async {
  final service = ref.watch(paymentServiceProvider);
  return service.getActiveBoost(hotelId);
});

final activePromotionsProvider = FutureProvider.family<List<PromotionModel>, String?>((ref, city) async {
  final service = ref.watch(paymentServiceProvider);
  return service.getActivePromotions(city: city);
});
