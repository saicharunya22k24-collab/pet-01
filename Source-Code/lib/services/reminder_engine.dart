import '../extensions/pet_health_extensions.dart';
import '../models/deworming.dart';
import '../models/pet.dart';
import '../models/vaccination.dart';

enum ReminderKind { vaccination, deworming }

class ReminderItem {
  final String dedupeKey;
  final String recordId;
  final String petId;
  final String petName;
  final ReminderKind kind;
  final String title;
  final DateTime dueDate;
  final int daysRemaining;

  const ReminderItem({
    required this.dedupeKey,
    required this.recordId,
    required this.petId,
    required this.petName,
    required this.kind,
    required this.title,
    required this.dueDate,
    required this.daysRemaining,
  });

  bool get isOverdue => daysRemaining < 0;
}

class ReminderEngine {
  static const alertOffsetsDays = [30, 7, 1, 0];

  List<ReminderItem> computeUpcoming({
    required List<Pet> pets,
    required List<VaccinationRecord> vaccinations,
    required List<DewormingRecord> dewormings,
    int windowDays = 45,
  }) {
    final petMap = {for (final p in pets) p.id: p};
    final seen = <String>{};
    final items = <ReminderItem>[];

    for (final v in vaccinations) {
      final pet = petMap[v.petId];
      if (pet == null) continue;
      final days = v.nextDueDate.daysFromToday;
      final key = 'vax:${v.id}:${v.nextDueDate.toIso8601String()}';
      if (days <= windowDays && seen.add(key)) {
        items.add(ReminderItem(
          dedupeKey: key,
          recordId: v.id,
          petId: pet.id,
          petName: pet.name,
          kind: ReminderKind.vaccination,
          title: '${v.vaccineName} booster',
          dueDate: v.nextDueDate,
          daysRemaining: days,
        ));
      }
    }

    for (final d in dewormings) {
      final pet = petMap[d.petId];
      if (pet == null) continue;
      final days = d.nextDueDate.daysFromToday;
      final key = 'dew:${d.id}:${d.nextDueDate.toIso8601String()}';
      if (days <= windowDays && seen.add(key)) {
        items.add(ReminderItem(
          dedupeKey: key,
          recordId: d.id,
          petId: pet.id,
          petName: pet.name,
          kind: ReminderKind.deworming,
          title: '${d.productName} deworming',
          dueDate: d.nextDueDate,
          daysRemaining: days,
        ));
      }
    }

    items.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return items;
  }
}
