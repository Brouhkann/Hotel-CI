class PromotionModel {
  final String id;
  final String hotelId;
  final String? roomId;
  final int originalPrice;
  final int promoPrice;
  final int discountPercent;
  final int commissionAmount;
  final DateTime startsAt;
  final DateTime expiresAt;
  final bool isActive;
  // Joined fields
  final String? hotelName;
  final String? hotelCity;
  final String? hotelPhoto;
  final String? roomName;

  PromotionModel({
    required this.id,
    required this.hotelId,
    this.roomId,
    required this.originalPrice,
    required this.promoPrice,
    required this.discountPercent,
    required this.commissionAmount,
    required this.startsAt,
    required this.expiresAt,
    required this.isActive,
    this.hotelName,
    this.hotelCity,
    this.hotelPhoto,
    this.roomName,
  });

  Duration get timeRemaining => expiresAt.difference(DateTime.now());
  bool get isExpired => DateTime.now().isAfter(expiresAt);

  factory PromotionModel.fromJson(Map<String, dynamic> json) {
    final hotel = json['hotels'] as Map<String, dynamic>?;
    final room = json['rooms'] as Map<String, dynamic>?;

    return PromotionModel(
      id: json['id'] as String,
      hotelId: json['hotel_id'] as String,
      roomId: json['room_id'] as String?,
      originalPrice: json['original_price'] as int,
      promoPrice: json['promo_price'] as int,
      discountPercent: json['discount_percent'] as int,
      commissionAmount: json['commission_amount'] as int,
      startsAt: DateTime.parse(json['starts_at'] as String),
      expiresAt: DateTime.parse(json['expires_at'] as String),
      isActive: json['is_active'] as bool,
      hotelName: hotel?['name'] as String?,
      hotelCity: hotel?['city'] as String?,
      hotelPhoto: (hotel?['photos'] as List?)?.firstOrNull as String?,
      roomName: room?['name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hotel_id': hotelId,
      'room_id': roomId,
      'original_price': originalPrice,
      'promo_price': promoPrice,
      'discount_percent': discountPercent,
      'commission_amount': commissionAmount,
      'starts_at': startsAt.toIso8601String(),
      'expires_at': expiresAt.toIso8601String(),
      'is_active': isActive,
    };
  }
}
