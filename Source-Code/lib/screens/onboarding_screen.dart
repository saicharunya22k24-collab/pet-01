import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/pet.dart';
import '../providers/pet_health_provider.dart';
import '../services/microchip_validator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _breedCtrl = TextEditingController();
  final _weightCtrl = TextEditingController(text: '10.0');
  final _microchipCtrl = TextEditingController();
  final _registryCtrl = TextEditingController();
  final _ownerNameCtrl = TextEditingController();
  final _ownerPhoneCtrl = TextEditingController();
  final _vetNameCtrl = TextEditingController();
  final _vetPhoneCtrl = TextEditingController();

  PetSpecies _species = PetSpecies.dog;
  DateTime _dob = DateTime.now().subtract(const Duration(days: 365));

  @override
  void dispose() {
    _nameCtrl.dispose();
    _breedCtrl.dispose();
    _weightCtrl.dispose();
    _microchipCtrl.dispose();
    _registryCtrl.dispose();
    _ownerNameCtrl.dispose();
    _ownerPhoneCtrl.dispose();
    _vetNameCtrl.dispose();
    _vetPhoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob,
      firstDate: DateTime(1995),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _dob = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final chipRaw = _microchipCtrl.text.trim();
    final pet = Pet(
      id: const Uuid().v4(),
      name: _nameCtrl.text.trim(),
      species: _species,
      breed: _breedCtrl.text.trim(),
      dateOfBirth: _dob,
      weightKg: double.tryParse(_weightCtrl.text.trim()) ?? 0,
      microchipNumber:
          chipRaw.isEmpty ? null : MicrochipValidator.normalize(chipRaw),
      microchipRegistry:
          _registryCtrl.text.trim().isEmpty ? null : _registryCtrl.text.trim(),
      ownerName: _ownerNameCtrl.text.trim(),
      ownerPhone: _ownerPhoneCtrl.text.trim(),
      primaryVetName:
          _vetNameCtrl.text.trim().isEmpty ? null : _vetNameCtrl.text.trim(),
      primaryVetPhone:
          _vetPhoneCtrl.text.trim().isEmpty ? null : _vetPhoneCtrl.text.trim(),
    );

    await context.read<PetHealthProvider>().addPet(pet);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Pet')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Pet name *'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<PetSpecies>(
              value: _species,
              decoration: const InputDecoration(labelText: 'Species'),
              items: PetSpecies.values
                  .map((s) => DropdownMenuItem(
                        value: s,
                        child: Text(s.name.toUpperCase()),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _species = v);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _breedCtrl,
              decoration: const InputDecoration(labelText: 'Breed *'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date of birth'),
              subtitle: Text('${_dob.year}-${_dob.month.toString().padLeft(2, '0')}-${_dob.day.toString().padLeft(2, '0')}'),
              trailing: TextButton(
                onPressed: _pickDob,
                child: const Text('Change'),
              ),
            ),
            TextFormField(
              controller: _weightCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Weight (kg)'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _microchipCtrl,
              decoration: const InputDecoration(
                labelText: 'Microchip number (15-digit ISO or legacy)',
              ),
              validator: MicrochipValidator.validate,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _registryCtrl,
              decoration: const InputDecoration(
                labelText: 'Microchip registry (optional)',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ownerNameCtrl,
              decoration: const InputDecoration(labelText: 'Owner name *'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ownerPhoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Owner phone *'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _vetNameCtrl,
              decoration:
                  const InputDecoration(labelText: 'Primary vet name (optional)'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _vetPhoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Primary vet phone (optional)',
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('Save Pet Profile'),
            ),
          ],
        ),
      ),
    );
  }
}
