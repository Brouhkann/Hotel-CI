import 'package:flutter/material.dart';
import 'package:hotel_ci/config/colors.dart';

class AmenityChip extends StatelessWidget {
  final String name;

  const AmenityChip({super.key, required this.name});

  static const _icons = {
    'WiFi': Icons.wifi,
    'Piscine': Icons.pool,
    'Parking': Icons.local_parking,
    'Restaurant': Icons.restaurant,
    'Bar': Icons.local_bar,
    'Climatisation': Icons.ac_unit,
    'Room Service': Icons.room_service,
    'Salle de sport': Icons.fitness_center,
    'Spa': Icons.spa,
    'Blanchisserie': Icons.local_laundry_service,
    'Transfert aéroport': Icons.airport_shuttle,
    'Petit-déjeuner inclus': Icons.free_breakfast,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _icons[name] ?? Icons.check_circle_outline,
            size: 14,
            color: AppColors.primary,
          ),
          const SizedBox(width: 4),
          Text(
            name,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
