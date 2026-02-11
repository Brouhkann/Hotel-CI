class HotelModel {
  final String id;
  final String ownerId;
  final String name;
  final String city;
  final String address;
  final String? description;
  final double? latitude;
  final double? longitude;
  final String? phone;
  final String? whatsapp;
  final List<String> amenities;
  final List<String> photos;
  final bool isActive;
  final DateTime createdAt;
  // Computed fields from joins
  final double? minPrice;
  final double? dailyBudget;
  final bool hasBoosted;
  final bool hasPromo;

  HotelModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.city,
    required this.address,
    this.description,
    this.latitude,
    this.longitude,
    this.phone,
    this.whatsapp,
    this.amenities = const [],
    this.photos = const [],
    this.isActive = true,
    required this.createdAt,
    this.minPrice,
    this.dailyBudget,
    this.hasBoosted = false,
    this.hasPromo = false,
  });

  factory HotelModel.fromJson(Map<String, dynamic> json) {
    return HotelModel(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      name: json['name'] as String,
      city: json['city'] as String,
      address: json['address'] as String,
      description: json['description'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      phone: json['phone'] as String?,
      whatsapp: json['whatsapp'] as String?,
      amenities: List<String>.from(json['amenities'] ?? []),
      photos: List<String>.from(json['photos'] ?? []),
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      minPrice: (json['min_price'] as num?)?.toDouble(),
      dailyBudget: (json['daily_budget'] as num?)?.toDouble(),
      hasBoosted: json['has_boosted'] as bool? ?? false,
      hasPromo: json['has_promo'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'owner_id': ownerId,
      'name': name,
      'city': city,
      'address': address,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'phone': phone,
      'whatsapp': whatsapp,
      'amenities': amenities,
      'photos': photos,
      'is_active': isActive,
    };
  }

  HotelModel copyWith({
    String? name,
    String? city,
    String? address,
    String? description,
    double? latitude,
    double? longitude,
    String? phone,
    String? whatsapp,
    List<String>? amenities,
    List<String>? photos,
    bool? isActive,
  }) {
    return HotelModel(
      id: id,
      ownerId: ownerId,
      name: name ?? this.name,
      city: city ?? this.city,
      address: address ?? this.address,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      amenities: amenities ?? this.amenities,
      photos: photos ?? this.photos,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      minPrice: minPrice,
      dailyBudget: dailyBudget,
      hasBoosted: hasBoosted,
      hasPromo: hasPromo,
    );
  }
}
