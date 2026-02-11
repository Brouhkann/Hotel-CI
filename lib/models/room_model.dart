class RoomModel {
  final String id;
  final String hotelId;
  final String type;
  final String name;
  final int price;
  final int capacity;
  final String? description;
  final List<String> photos;
  final bool isAvailable;

  RoomModel({
    required this.id,
    required this.hotelId,
    required this.type,
    required this.name,
    required this.price,
    required this.capacity,
    this.description,
    this.photos = const [],
    this.isAvailable = true,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    return RoomModel(
      id: json['id'] as String,
      hotelId: json['hotel_id'] as String,
      type: json['type'] as String,
      name: json['name'] as String,
      price: json['price'] as int,
      capacity: json['capacity'] as int,
      description: json['description'] as String?,
      photos: List<String>.from(json['photos'] ?? []),
      isAvailable: json['is_available'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hotel_id': hotelId,
      'type': type,
      'name': name,
      'price': price,
      'capacity': capacity,
      'description': description,
      'photos': photos,
      'is_available': isAvailable,
    };
  }
}
