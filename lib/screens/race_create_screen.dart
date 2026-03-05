import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../config/api_config.dart';
import '../services/location_service.dart';
import '../services/race_service.dart';
import '../theme/app_theme.dart';

class RaceCreateScreen extends StatefulWidget {
  const RaceCreateScreen({super.key});

  @override
  State<RaceCreateScreen> createState() => _RaceCreateScreenState();
}

class _RaceCreateScreenState extends State<RaceCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _prixController = TextEditingController();
  final _contactNomController = TextEditingController();
  final _contactEmailController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  final MapController _mapController = MapController();

  DateTime? _selectedDate;
  XFile? _photo;
  bool _isSubmitting = false;
  LatLng _selectedLatLng = const LatLng(48.8566, 2.3522);

  @override
  void initState() {
    super.initState();
    _latitudeController.text = _selectedLatLng.latitude.toStringAsFixed(7);
    _longitudeController.text = _selectedLatLng.longitude.toStringAsFixed(7);
  }

  @override
  void dispose() {
    _nomController.dispose();
    _descriptionController.dispose();
    _prixController.dispose();
    _contactNomController.dispose();
    _contactEmailController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (time == null) return;

    setState(() {
      _selectedDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _getLocation() async {
    final locationService = context.read<LocationService>();
    try {
      final position = await locationService.getCurrentPosition();
      _selectedLatLng = LatLng(position.latitude, position.longitude);
      _latitudeController.text = _selectedLatLng.latitude.toStringAsFixed(7);
      _longitudeController.text = _selectedLatLng.longitude.toStringAsFixed(7);
      _mapController.move(_selectedLatLng, 12);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Position mise à jour.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (image != null) {
      setState(() {
        _photo = image;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner une date.')),
      );
      return;
    }
    if (_photo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner une photo.')),
      );
      return;
    }

    final lat = double.tryParse(_latitudeController.text);
    final lng = double.tryParse(_longitudeController.text);
    if (lat == null || lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez récupérer la position.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final raceService = context.read<RaceService>();
      final dateStr = DateFormat('yyyy-MM-dd HH:mm:ss').format(_selectedDate!);

      await raceService.createRace(
        nom: _nomController.text.trim(),
        description: _descriptionController.text.trim(),
        dateEvent: dateStr,
        prix: int.parse(_prixController.text.trim()),
        latitude: lat,
        longitude: lng,
        contactNom: _contactNomController.text.trim(),
        contactEmail: _contactEmailController.text.trim(),
        photoPath: _photo!.path,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Course créée avec succès.')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = _selectedDate == null
        ? 'Sélectionner une date'
        : DateFormat('dd/MM/yyyy HH:mm').format(_selectedDate!);

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(title: const Text('Créer une course')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sectionLabel('INFORMATIONS GÉNÉRALES'),
              const SizedBox(height: 10),
              _formCard([
                _fieldLabel('Nom de la course'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _nomController,
                  decoration: const InputDecoration(hintText: 'Ex: Trail des Alpes'),
                  validator: (v) => (v == null || v.isEmpty) ? 'Nom requis.' : null,
                ),
                const SizedBox(height: 14),
                _fieldLabel('Description'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(hintText: 'Décrivez la course...'),
                  maxLines: 3,
                  validator: (v) => (v == null || v.isEmpty) ? 'Description requise.' : null,
                ),
                const SizedBox(height: 14),
                _fieldLabel('Prix (€)'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _prixController,
                  decoration: const InputDecoration(hintText: 'Ex: 25'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Prix requis.';
                    final price = int.tryParse(v);
                    if (price == null || price < 0) return 'Prix invalide.';
                    return null;
                  },
                ),
              ]),

              const SizedBox(height: 20),
              _sectionLabel('DATE DE L\'ÉVÉNEMENT'),
              const SizedBox(height: 10),
              _formCard([
                InkWell(
                  onTap: _pickDateTime,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _selectedDate != null ? AppTheme.primary : AppTheme.border,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      color: AppTheme.cardSurface,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                          color: _selectedDate != null ? AppTheme.primary : AppTheme.textMuted,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          dateLabel,
                          style: TextStyle(
                            fontSize: 14,
                            color: _selectedDate != null ? AppTheme.textPrimary : AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ]),

              const SizedBox(height: 20),
              _sectionLabel('LOCALISATION'),
              const SizedBox(height: 10),
              _formCard([
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('Latitude'),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _latitudeController,
                            readOnly: true,
                            decoration: const InputDecoration(hintText: '—'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('Longitude'),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _longitudeController,
                            readOnly: true,
                            decoration: const InputDecoration(hintText: '—'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 220,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: _selectedLatLng,
                        initialZoom: 13,
                        onTap: (tapPosition, latLng) {
                          setState(() {
                            _selectedLatLng = latLng;
                            _latitudeController.text =
                                _selectedLatLng.latitude.toStringAsFixed(7);
                            _longitudeController.text =
                                _selectedLatLng.longitude.toStringAsFixed(7);
                          });
                        },
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: '${ApiConfig.baseUrl}/tiles/{z}/{x}/{y}',
                          maxZoom: 19,
                          userAgentPackageName: 'com.example.finisher_mobile',
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: _selectedLatLng,
                              width: 40,
                              height: 40,
                              child: const Icon(Icons.location_pin,
                                  color: Colors.red, size: 40),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Cliquez sur la carte pour definir la position.',
                  style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _getLocation,
                  icon: const Icon(Icons.my_location, size: 16),
                  label: const Text('Utiliser ma position'),
                ),
              ]),

              const SizedBox(height: 20),
              _sectionLabel('CONTACT'),
              const SizedBox(height: 10),
              _formCard([
                _fieldLabel('Nom du contact'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _contactNomController,
                  decoration: const InputDecoration(hintText: 'Ex: Jean Dupont'),
                  validator: (v) => (v == null || v.isEmpty) ? 'Nom requis.' : null,
                ),
                const SizedBox(height: 14),
                _fieldLabel('Email du contact'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _contactEmailController,
                  decoration: const InputDecoration(hintText: 'contact@example.com'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Email requis.';
                    if (!v.contains('@')) return 'Email invalide.';
                    return null;
                  },
                ),
              ]),

              const SizedBox(height: 20),
              _sectionLabel('PHOTO'),
              const SizedBox(height: 10),
              _formCard([
                OutlinedButton.icon(
                  onPressed: _pickPhoto,
                  icon: const Icon(Icons.photo_library_outlined, size: 16),
                  label: Text(_photo == null ? 'Choisir une photo' : 'Photo sélectionnée ✓'),
                  style: _photo != null
                      ? OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.success,
                          side: const BorderSide(color: AppTheme.success, width: 1.5),
                        )
                      : null,
                ),
              ]),

              const SizedBox(height: 28),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Créer la course'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppTheme.textMuted,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppTheme.textPrimary,
      ),
    );
  }

  Widget _formCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}
