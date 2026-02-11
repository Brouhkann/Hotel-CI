class BoostModel {
  final String id;
  final String hotelId;
  final int totalAmount;
  final int remainingAmount;
  final int durationDays;
  final int remainingDays;
  final double dailyBudget;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;

  BoostModel({
    required this.id,
    required this.hotelId,
    required this.totalAmount,
    required this.remainingAmount,
    required this.durationDays,
    required this.remainingDays,
    required this.dailyBudget,
    required this.startDate,
    required this.endDate,
    required this.isActive,
  });

  factory BoostModel.fromJson(Map<String, dynamic> json) {
    return BoostModel(
      id: json['id'] as String,
      hotelId: json['hotel_id'] as String,
      totalAmount: json['total_amount'] as int,
      remainingAmount: json['remaining_amount'] as int,
      durationDays: json['duration_days'] as int,
      remainingDays: json['remaining_days'] as int,
      dailyBudget: (json['daily_budget'] as num).toDouble(),
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      isActive: json['is_active'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hotel_id': hotelId,
      'total_amount': totalAmount,
      'remaining_amount': remainingAmount,
      'duration_days': durationDays,
      'remaining_days': remainingDays,
      'daily_budget': dailyBudget,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'is_active': isActive,
    };
  }
}
