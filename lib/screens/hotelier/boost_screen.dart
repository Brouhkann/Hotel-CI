import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hotel_ci/config/colors.dart';
import 'package:hotel_ci/providers/boost_provider.dart';
import 'package:hotel_ci/utils/formatters.dart';
import 'package:hotel_ci/utils/extensions.dart';

class BoostScreen extends ConsumerStatefulWidget {
  final String hotelId;

  const BoostScreen({super.key, required this.hotelId});

  @override
  ConsumerState<BoostScreen> createState() => _BoostScreenState();
}

class _BoostScreenState extends ConsumerState<BoostScreen> {
  int _amount = 10000;
  int _duration = 7;
  bool _loading = false;

  double get _dailyBudget => _amount / _duration;

  static const _amounts = [5000, 10000, 25000, 50000, 100000];
  static const _durations = [3, 7, 14, 30];

  Future<void> _boost() async {
    setState(() => _loading = true);
    try {
      final existing =
          ref.read(activeBoostProvider(widget.hotelId)).valueOrNull;

      if (existing != null) {
        await ref.read(paymentServiceProvider).increaseBoost(
              boostId: existing.id,
              additionalAmount: _amount,
              newDurationDays: _duration,
            );
        if (mounted) context.showSnack('Boost augmenté !');
      } else {
        await ref.read(paymentServiceProvider).createBoost(
              hotelId: widget.hotelId,
              amount: _amount,
              durationDays: _duration,
            );
        if (mounted) context.showSnack('Boost activé !');
      }

      ref.invalidate(activeBoostProvider(widget.hotelId));
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) context.showSnack('Erreur: $e', isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final boostAsync = ref.watch(activeBoostProvider(widget.hotelId));

    return Scaffold(
      appBar: AppBar(title: const Text('Booster mon hôtel')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current boost info
            boostAsync.when(
              loading: () => const SizedBox(),
              error: (_, __) => const SizedBox(),
              data: (boost) {
                if (boost == null) return const SizedBox();
                return Card(
                  color: AppColors.accentLight,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.rocket_launch,
                                color: AppColors.accent),
                            SizedBox(width: 8),
                            Text(
                              'Boost actif',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.accent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                            'Budget/jour : ${Formatters.price(boost.dailyBudget.toInt())}'),
                        Text(
                            'Restant : ${Formatters.price(boost.remainingAmount)} / ${boost.remainingDays}j'),
                        Text(
                            'Expire le ${Formatters.date(boost.endDate)}'),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Explanation
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Comment ça marche ?',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _InfoRow(
                      icon: Icons.trending_up,
                      text:
                          'Votre hôtel apparaît en priorité dans les résultats',
                    ),
                    _InfoRow(
                      icon: Icons.calculate,
                      text:
                          'Budget journalier = montant total ÷ nombre de jours',
                    ),
                    _InfoRow(
                      icon: Icons.sort,
                      text:
                          'Plus votre budget/jour est élevé, plus vous êtes visible',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Amount selection
            const Text(
              'Montant',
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
              children: _amounts.map((a) {
                final selected = _amount == a;
                return ChoiceChip(
                  label: Text(Formatters.price(a)),
                  selected: selected,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.text,
                    fontWeight: FontWeight.w500,
                  ),
                  onSelected: (_) => setState(() => _amount = a),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Duration selection
            const Text(
              'Durée',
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
                final selected = _duration == d;
                return ChoiceChip(
                  label: Text('$d jours'),
                  selected: selected,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.text,
                    fontWeight: FontWeight.w500,
                  ),
                  onSelected: (_) => setState(() => _duration = d),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Summary
            Card(
              color: AppColors.primaryLight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Montant total'),
                        Text(
                          Formatters.price(_amount),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Durée'),
                        Text(
                          '$_duration jours',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Budget/jour',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        Text(
                          Formatters.price(_dailyBudget.toInt()),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _boost,
                icon: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.rocket_launch),
                label: Text(
                  boostAsync.valueOrNull != null
                      ? 'Augmenter le boost'
                      : 'Activer le boost',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
