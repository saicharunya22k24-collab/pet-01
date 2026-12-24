import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../providers/pet_health_provider.dart';
import '../services/passport_pdf_service.dart';

class PassportScreen extends StatefulWidget {
  final String? initialPetId;
  const PassportScreen({super.key, this.initialPetId});

  @override
  State<PassportScreen> createState() => _PassportScreenState();
}

class _PassportScreenState extends State<PassportScreen> {
  String? _selectedPetId;
  PassportMode _mode = PassportMode.boarding;
  bool _includePrivateNotes = false;

  @override
  void initState() {
    super.initState();
    _selectedPetId = widget.initialPetId;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetHealthProvider>();
    final pets = provider.pets;
    final selected = pets.isEmpty
        ? null
        : pets.firstWhere(
            (p) => p.id == _selectedPetId,
            orElse: () => pets.first,
          );
    final activeLink =
        selected == null ? null : provider.activeShareLink(selected.id);
    final shareUrl = activeLink?.buildUrl('https://petpassport.example');

    return Scaffold(
      appBar: AppBar(title: const Text('Shareable Passport PDF')),
      body: selected == null
          ? const Center(child: Text('Add a pet first to generate a passport.'))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    value: selected.id,
                    decoration: const InputDecoration(labelText: 'Select Pet'),
                    items: pets
                        .map((p) => DropdownMenuItem(
                              value: p.id,
                              child: Text(p.name),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedPetId = v),
                  ),
                  const SizedBox(height: 16),
                  SegmentedButton<PassportMode>(
                    segments: const [
                      ButtonSegment(
                        value: PassportMode.boarding,
                        label: Text('Boarding'),
                      ),
                      ButtonSegment(
                        value: PassportMode.travel,
                        label: Text('Travel'),
                      ),
                      ButtonSegment(
                        value: PassportMode.emergency,
                        label: Text('Emergency'),
                      ),
                    ],
                    selected: {_mode},
                    onSelectionChanged: (s) => setState(() => _mode = s.first),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Include private vet notes'),
                    value: _includePrivateNotes,
                    onChanged: (v) => setState(() => _includePrivateNotes = v),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.qr_code),
                          label: Text(
                            activeLink == null
                                ? 'Create 7-day Share QR'
                                : 'Rotate Share QR',
                          ),
                          onPressed: () =>
                              provider.createOrRotateShareLink(selected.id),
                        ),
                      ),
                      if (activeLink != null) ...[
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () =>
                              provider.revokeShareLink(selected.id),
                          child: const Text('Revoke'),
                        ),
                      ],
                    ],
                  ),
                  if (shareUrl != null) ...[
                    const SizedBox(height: 12),
                    Center(
                      child: QrImageView(
                        data: shareUrl,
                        size: 132,
                      ),
                    ),
                    Text(
                      shareUrl,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  const Spacer(),
                  FilledButton.icon(
                    icon: const Icon(Icons.share),
                    label: const Text('Generate & Share PDF'),
                    onPressed: () async {
                      final bytes = await PassportPdfService().buildPassport(
                        pet: selected,
                        mode: _mode,
                        vaccinations: provider.vaccinesFor(selected.id),
                        dewormings: provider.dewormingsFor(selected.id),
                        allergies: provider.allergiesFor(selected.id),
                        history: provider.historyFor(selected.id),
                        vetNotes: provider.vetNotesFor(
                          selected.id,
                          includePrivate: _includePrivateNotes,
                        ),
                        includePrivateNotes: _includePrivateNotes,
                        shareUrl: shareUrl,
                      );
                      await Printing.sharePdf(
                        bytes: bytes,
                        filename: '${selected.name}_passport_${_mode.name}.pdf',
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }
}
