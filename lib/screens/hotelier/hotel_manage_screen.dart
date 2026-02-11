import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hotel_ci/config/colors.dart';
import 'package:hotel_ci/config/constants.dart';
import 'package:hotel_ci/providers/auth_provider.dart';
import 'package:hotel_ci/providers/hotels_provider.dart';
import 'package:hotel_ci/utils/extensions.dart';

class HotelManageScreen extends ConsumerStatefulWidget {
  final String? hotelId;

  const HotelManageScreen({super.key, this.hotelId});

  @override
  ConsumerState<HotelManageScreen> createState() => _HotelManageScreenState();
}

class _HotelManageScreenState extends ConsumerState<HotelManageScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();
  String? _city;
  List<String> _amenities = [];
  bool _loading = false;
  bool _isEdit = false;

  @override
  void initState() {
    super.initState();
    if (widget.hotelId != null) {
      _isEdit = true;
      _loadHotel();
    }
  }

  Future<void> _loadHotel() async {
    try {
      final hotel =
          await ref.read(hotelServiceProvider).getHotel(widget.hotelId!);
      _nameController.text = hotel.name;
      _addressController.text = hotel.address;
      _descriptionController.text = hotel.description ?? '';
      _phoneController.text = hotel.phone ?? '';
      _whatsappController.text = hotel.whatsapp ?? '';
      _latController.text = hotel.latitude?.toString() ?? '';
      _lngController.text = hotel.longitude?.toString() ?? '';
      setState(() {
        _city = hotel.city;
        _amenities = List.from(hotel.amenities);
      });
    } catch (e) {
      if (mounted) context.showSnack('Erreur: $e', isError: true);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_city == null) {
      context.showSnack('Veuillez sélectionner une ville', isError: true);
      return;
    }

    setState(() => _loading = true);
    try {
      final service = ref.read(hotelServiceProvider);
      final data = {
        'name': _nameController.text.trim(),
        'city': _city,
        'address': _addressController.text.trim(),
        'description': _descriptionController.text.trim(),
        'phone': _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        'whatsapp': _whatsappController.text.trim().isEmpty
            ? null
            : _whatsappController.text.trim(),
        'latitude': _latController.text.trim().isEmpty
            ? null
            : double.tryParse(_latController.text),
        'longitude': _lngController.text.trim().isEmpty
            ? null
            : double.tryParse(_lngController.text),
        'amenities': _amenities,
        'photos': <String>[],
        'is_active': true,
      };

      if (_isEdit) {
        await service.updateHotel(widget.hotelId!, data);
        if (mounted) context.showSnack('Hôtel mis à jour');
      } else {
        final userId = ref.read(authServiceProvider).currentUser!.id;
        data['owner_id'] = userId;
        await service.createHotel(data);
        if (mounted) context.showSnack('Hôtel créé');
      }

      if (mounted) {
        ref.invalidate(myHotelsProvider);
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
    _nameController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Modifier l\'hôtel' : 'Nouvel hôtel'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nom de l\'hôtel *',
                  prefixIcon: Icon(Icons.hotel),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Nom requis' : null,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _city,
                decoration: const InputDecoration(
                  labelText: 'Ville *',
                  prefixIcon: Icon(Icons.location_city),
                ),
                items: AppConstants.cities
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _city = v),
                validator: (v) => v == null ? 'Ville requise' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Adresse *',
                  prefixIcon: Icon(Icons.location_on),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Adresse requise' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  prefixIcon: Icon(Icons.description),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Téléphone',
                  prefixIcon: Icon(Icons.phone),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _whatsappController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'WhatsApp (avec indicatif, ex: 2250700000000)',
                  prefixIcon: Icon(Icons.chat),
                ),
              ),
              const SizedBox(height: 16),

              // GPS
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _latController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Latitude',
                        prefixIcon: Icon(Icons.gps_fixed),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _lngController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Longitude',
                        prefixIcon: Icon(Icons.gps_fixed),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Amenities
              const Text(
                'Équipements',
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
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _save,
                  child: _loading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(_isEdit ? 'Enregistrer' : 'Créer l\'hôtel'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
