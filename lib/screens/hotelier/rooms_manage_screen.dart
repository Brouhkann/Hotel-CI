import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hotel_ci/config/colors.dart';
import 'package:hotel_ci/config/constants.dart';
import 'package:hotel_ci/providers/hotels_provider.dart';
import 'package:hotel_ci/widgets/room_card.dart';
import 'package:hotel_ci/utils/extensions.dart';

class RoomsManageScreen extends ConsumerStatefulWidget {
  final String hotelId;

  const RoomsManageScreen({super.key, required this.hotelId});

  @override
  ConsumerState<RoomsManageScreen> createState() => _RoomsManageScreenState();
}

class _RoomsManageScreenState extends ConsumerState<RoomsManageScreen> {
  void _showAddEditDialog({String? roomId}) {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final capacityController = TextEditingController(text: '2');
    final descController = TextEditingController();
    String type = AppConstants.roomTypes.first;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(roomId != null ? 'Modifier la chambre' : 'Nouvelle chambre'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: type,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: AppConstants.roomTypes
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (v) => setDialogState(() => type = v!),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: nameController,
                    decoration:
                        const InputDecoration(labelText: 'Nom (ex: Chambre 101)'),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Requis' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Prix (FCFA/nuit)'),
                    validator: (v) =>
                        v == null || int.tryParse(v) == null ? 'Prix requis' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: capacityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Capacité (pers.)'),
                    validator: (v) =>
                        v == null || int.tryParse(v) == null ? 'Requis' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descController,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                try {
                  final service = ref.read(hotelServiceProvider);
                  final data = {
                    'hotel_id': widget.hotelId,
                    'type': type,
                    'name': nameController.text.trim(),
                    'price': int.parse(priceController.text),
                    'capacity': int.parse(capacityController.text),
                    'description': descController.text.trim(),
                    'photos': <String>[],
                    'is_available': true,
                  };

                  if (roomId != null) {
                    await service.updateRoom(roomId, data);
                  } else {
                    await service.createRoom(data);
                  }

                  ref.invalidate(hotelRoomsProvider(widget.hotelId));
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (mounted) {
                    context.showSnack(
                        roomId != null ? 'Chambre modifiée' : 'Chambre ajoutée');
                  }
                } catch (e) {
                  if (mounted) {
                    context.showSnack('Erreur: $e', isError: true);
                  }
                }
              },
              child: Text(roomId != null ? 'Modifier' : 'Ajouter'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rooms = ref.watch(hotelRoomsProvider(widget.hotelId));

    return Scaffold(
      appBar: AppBar(title: const Text('Gestion des chambres')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(),
        child: const Icon(Icons.add),
      ),
      body: rooms.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
        data: (list) {
          if (list.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bed_outlined, size: 64, color: AppColors.outline),
                  SizedBox(height: 12),
                  Text(
                    'Aucune chambre',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Appuyez sur + pour ajouter',
                    style: TextStyle(
                        fontSize: 13, color: AppColors.textSecondary),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final room = list[i];
              return Dismissible(
                key: Key(room.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 16),
                  color: AppColors.lastMinute,
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (_) async {
                  return await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Supprimer'),
                      content: Text('Supprimer ${room.name} ?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Annuler'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.lastMinute,
                          ),
                          child: const Text('Supprimer'),
                        ),
                      ],
                    ),
                  );
                },
                onDismissed: (_) async {
                  await ref.read(hotelServiceProvider).deleteRoom(room.id);
                  ref.invalidate(hotelRoomsProvider(widget.hotelId));
                },
                child: RoomCard(
                  room: room,
                  onTap: () => _showAddEditDialog(roomId: room.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
