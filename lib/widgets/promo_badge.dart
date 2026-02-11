import 'package:flutter/material.dart';
import 'package:hotel_ci/config/colors.dart';

class PromoBadge extends StatelessWidget {
  final int? discountPercent;

  const PromoBadge({super.key, this.discountPercent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.lastMinute,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.local_fire_department, size: 12, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            discountPercent != null ? '-$discountPercent%' : 'Promo',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
