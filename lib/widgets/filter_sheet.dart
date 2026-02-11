import 'package:flutter/material.dart';
import 'package:hotel_ci/config/colors.dart';
import 'package:hotel_ci/config/constants.dart';

class FilterSheet extends StatefulWidget {
  final String? initialCity;
  final int? initialMaxPrice;
  final List<String> initialAmenities;
  final void Function(String? city, int? maxPrice, List<String> amenities) onApply;

  const FilterSheet({
    super.key,
    this.initialCity,
    this.initialMaxPrice,
    this.initialAmenities = const [],
    required this.onApply,
  });

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  String? _city;
  double _maxPrice = 200000;
  List<String> _amenities = [];

  @override
  void initState() {
    super.initState();
    _city = widget.initialCity;
    _maxPrice = widget.initialMaxPrice?.toDouble() ?? 200000;
    _amenities = List.from(widget.initialAmenities);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Filtres',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 20),

          // City
          DropdownButtonFormField<String>(
            value: _city,
            decoration: const InputDecoration(
              labelText: 'Ville',
              prefixIcon: Icon(Icons.location_city_outlined),
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('Toutes les villes')),
              ...AppConstants.cities
                  .map((c) => DropdownMenuItem(value: c, child: Text(c))),
            ],
            onChanged: (v) => setState(() => _city = v),
          ),
          const SizedBox(height: 20),

          // Price
          Text(
            'Budget max : ${_maxPrice.toInt()} FCFA',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Slider(
            value: _maxPrice,
            min: 5000,
            max: 500000,
            divisions: 99,
            activeColor: AppColors.primary,
            onChanged: (v) => setState(() => _maxPrice = v),
          ),
          const SizedBox(height: 16),

          // Amenities
          const Text(
            'Équipements',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppConstants.amenities.map((a) {
              final selected = _amenities.contains(a);
              return FilterChip(
                label: Text(a),
                selected: selected,
                selectedColor: AppColors.primaryLight,
                checkmarkColor: AppColors.primary,
                onSelected: (v) {
                  setState(() {
                    if (v) {
                      _amenities.add(a);
                    } else {
                      _amenities.remove(a);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                widget.onApply(
                  _city,
                  _maxPrice.toInt(),
                  _amenities,
                );
                Navigator.pop(context);
              },
              child: const Text('Appliquer'),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
