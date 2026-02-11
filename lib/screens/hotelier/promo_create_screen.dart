import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hotel_ci/config/colors.dart';
import 'package:hotel_ci/providers/hotels_provider.dart';
import 'package:hotel_ci/providers/boost_provider.dart';
import 'package:hotel_ci/models/room_model.dart';
import 'package:hotel_ci/utils/formatters.dart';
import 'package:hotel_ci/utils/extensions.dart';

class PromoCreateScreen extends ConsumerStatefulWidget {
  final String hotelId;

  const PromoCreateScreen({super.key, required this.hotelId});

  @override
  ConsumerState<PromoCreateScreen> createState() => _PromoCreateScreenState();
}

class _PromoCreateScreenState extends ConsumerState<PromoCreateScreen> {
  RoomModel? _selectedRoom;
  final _promoPriceController = TextEditingController();
  int _durationHours = 24;
  bool _loading = false;

  static const _durations = [6, 12, 24, 48];

  int get _discount {
    if (_selectedRoom == null) return 0;
    final promo = int.tryParse(_promoPriceController.text) ?? 0;
    if (promo <= 0 || promo >= _selectedRoom!.price) return 0;
    return ((_selectedRoom!.price - promo) / _selectedRoom!.price * 100).round();
  }

  Future<void> _create() async {
    if (_selectedRoom == null) {
      context.showSnack('Sélectionnez une chambre', isError: true);
      return;
    }
    final promoPrice = int.tryParse(_promoPriceController.text);
    if (promoPrice == null || promoPrice <= 0) {
      context.showSnack('Prix promo invalide', isError: true);
      return;
    }
    if (promoPrice >= _selectedRoom!.price) {
      context.showSnack('Le prix promo doit être inférieur au prix original',
          isError: true);
      return;
    }

    setState(() => _loading = true);
    try {
      await ref.read(paymentServiceProvider).createPromotion(
            hotelId: widget.hotelId,
            roomId: _selectedRoom!.id,
            originalPrice: _selectedRoom!.price,
            promoPrice: promoPrice,
            durationHours: _durationHours,
          );
      if (mounted) {
        context.showSnack('Promotion créée !');
        context.pop();
      }
    } catch (e) {
      if (mounted) context.showSnack('Erreur: $e', isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _promoPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rooms = ref.watch(hotelRoomsProvider(widget.hotelId));

    return Scaffold(
      appBar: AppBar(title: const Text('Créer une promo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.lastMinute.withValues(alpha: 0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.local_fire_department,
                      color: AppColors.lastMinute),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Les promotions Last Minute attirent les voyageurs avec des réductions temporaires.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Room selection
            const Text(
              'Chambre',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 8),
            rooms.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Erreur: $e'),
              data: (list) => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: list.map((r) {
                  final selected = _selectedRoom?.id == r.id;
                  return ChoiceChip(
                    label: Text('${r.name} - ${Formatters.price(r.price)}'),
                    selected: selected,
                    selectedColor: AppColors.primaryLight,
                    onSelected: (_) =>
                        setState(() => _selectedRoom = r),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),

            // Promo price
            if (_selectedRoom != null) ...[
              Text(
                'Prix original : ${Formatters.price(_selectedRoom!.price)}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _promoPriceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Prix promo (FCFA)',
                  prefixIcon: Icon(Icons.sell),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              if (_discount > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.lastMinute,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '-$_discount%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 20),

            // Duration
            const Text(
              'Durée de la promo',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _durations.map((d) {
                final selected = _durationHours == d;
                return ChoiceChip(
                  label: Text('${d}h'),
                  selected: selected,
                  selectedColor: AppColors.lastMinute,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.text,
                  ),
                  onSelected: (_) =>
                      setState(() => _durationHours = d),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _create,
                icon: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.local_fire_department),
                label: const Text('Créer la promotion'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.lastMinute,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
