import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../extensions/pet_health_extensions.dart';
import '../models/pet.dart';

class PetCard extends StatelessWidget {
  final Pet pet;
  final ComplianceStatus status;
  final bool hasCriticalAllergy;
  final VoidCallback onTap;
  final VoidCallback onExportPassport;

  const PetCard({
    super.key,
    required this.pet,
    required this.status,
    required this.hasCriticalAllergy,
    required this.onTap,
    required this.onExportPassport,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    child: Text(
                      pet.name.isEmpty ? '?' : pet.name[0].toUpperCase(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pet.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text('${pet.breed} • ${pet.ageLabel}'),
                      ],
                    ),
                  ),
                  Chip(
                    label: Text(status.label),
                    labelStyle: TextStyle(color: status.color, fontSize: 12),
                    side: BorderSide(color: status.color),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.memory, size: 16),
                  const SizedBox(width: 6),
                  Expanded(child: Text(pet.formattedMicrochip)),
                  if ((pet.microchipNumber ?? '').isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.copy, size: 18),
                      tooltip: 'Copy microchip',
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: pet.microchipNumber!),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Microchip copied')),
                        );
                      },
                    ),
                ],
              ),
              if (hasCriticalAllergy)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text(
                    'Critical allergy on file',
                    style: TextStyle(
                      color: Color(0xFF991B1B),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonalIcon(
                  onPressed: onExportPassport,
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: const Text('Passport PDF'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
