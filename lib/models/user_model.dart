class UserModel {
  final String id;
  final String phone;
  final String email;
  final String name;
  final String role; // 'user' | 'hotelier'
  final String? city;
  final String? avatarUrl;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.phone,
    required this.email,
    required this.name,
    required this.role,
    this.city,
    this.avatarUrl,
    required this.createdAt,
  });

  bool get isHotelier => role == 'hotelier';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      role: json['role'] as String,
      city: json['city'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone': phone,
      'email': email,
      'name': name,
      'role': role,
      'city': city,
      'avatar_url': avatarUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? name,
    String? city,
    String? avatarUrl,
  }) {
    return UserModel(
      id: id,
      phone: phone,
      email: email,
      name: name ?? this.name,
      role: role,
      city: city ?? this.city,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt,
    );
  }
}
