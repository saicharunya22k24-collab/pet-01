import 'package:flutter/material.dart';
import '../extensions/pet_health_extensions.dart';
import '../models/allergy.dart';

class AllergyBanner extends StatelessWidget {
  final List<AllergyRecord> allergies;
  const AllergyBanner({super.key, required this.allergies});

  @override
  Widget build(BuildContext context) {
    if (allergies.isEmpty) return const SizedBox.shrink();
    final critical = allergies.any((a) => a.isCritical);
    final bg = critical ? const Color(0xFFFEE2E2) : const Color(0xFFFEF3C7);
    final fg = critical ? const Color(0xFF991B1B) : const Color(0xFF92400E);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fg.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'ALLERGIES: ${allergies.map((a) => '${a.allergen} (${a.severity.label})').join(', ')}',
              style: TextStyle(color: fg, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
