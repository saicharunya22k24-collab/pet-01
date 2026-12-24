import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../extensions/pet_health_extensions.dart';
import '../providers/pet_health_provider.dart';
import '../services/reminder_engine.dart';
import '../theme/app_theme.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetHealthProvider>();
    final pets = provider.pets;
    final items = ReminderEngine().computeUpcoming(
      pets: pets,
      vaccinations: pets.expand((p) => provider.vaccinesFor(p.id)).toList(),
      dewormings: pets.expand((p) => provider.dewormingsFor(p.id)).toList(),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Booster Reminders')),
      body: items.isEmpty
          ? const Center(child: Text('All caught up! No upcoming boosters.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final r = items[i];
                final color =
                    r.isOverdue ? AppColors.overdue : AppColors.dueSoon;
                return Card(
                  child: ListTile(
                    leading: Icon(
                      r.kind == ReminderKind.vaccination
                          ? Icons.vaccines
                          : Icons.medication,
                      color: color,
                    ),
                    title: Text('${r.petName} — ${r.title}'),
                    subtitle: Text(
                      r.isOverdue
                          ? 'Overdue (${r.dueDate.shortDate})'
                          : 'Due in ${r.daysRemaining}d (${r.dueDate.shortDate})',
                    ),
                    trailing: Wrap(
                      spacing: 4,
                      children: [
                        TextButton(
                          onPressed: () {
                            if (r.kind == ReminderKind.vaccination) {
                              provider.snoozeVaccination(r.recordId, 3);
                            } else {
                              provider.snoozeDeworming(r.recordId, 3);
                            }
                          },
                          child: const Text('+3d'),
                        ),
                        FilledButton.tonal(
                          onPressed: () {
                            if (r.kind == ReminderKind.vaccination) {
                              provider.completeVaccination(r.recordId);
                            } else {
                              provider.completeDeworming(r.recordId);
                            }
                          },
                          child: const Text('Done'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
