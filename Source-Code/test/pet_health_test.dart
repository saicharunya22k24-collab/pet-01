import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pet_health_passport/extensions/pet_health_extensions.dart';
import 'package:pet_health_passport/models/deworming.dart';
import 'package:pet_health_passport/models/pet.dart';
import 'package:pet_health_passport/models/vaccination.dart';
import 'package:pet_health_passport/services/ics_export_service.dart';
import 'package:pet_health_passport/services/microchip_validator.dart';
import 'package:pet_health_passport/services/reminder_engine.dart';
import 'package:pet_health_passport/services/seed_data.dart';
import 'package:pet_health_passport/services/share_link_service.dart';
import 'package:pet_health_passport/providers/pet_health_provider.dart';
import 'package:pet_health_passport/repositories/pet_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('accepts valid 15-digit ISO microchip', () {
    expect(MicrochipValidator.validate('985 112 004 567 891'), isNull);
  });

  test('rejects invalid microchip length', () {
    expect(MicrochipValidator.validate('12345'), isNotNull);
  });

  test('computes deworming next due date automatically', () {
    final given = DateTime(2026, 1, 1);
    final rec = DewormingRecord.autoDue(
      id: 'd1',
      petId: 'p1',
      productName: 'Drontal',
      dateGiven: given,
      weightKgAtDose: 10.0,
      dosage: '1 tablet',
      frequencyDays: 90,
    );
    expect(rec.nextDueDate, DateTime(2026, 4, 1));
  });

  test('reminder engine sorts and deduplicates booster records', () {
    final pet = Pet(
      id: 'p1',
      name: 'Bella',
      species: PetSpecies.dog,
      breed: 'Golden Retriever',
      dateOfBirth: DateTime(2020, 1, 1),
      weightKg: 28,
      ownerName: 'Priya',
      ownerPhone: '9999999999',
    );
    final dueSoon = DateTime.now().add(const Duration(days: 5));
    final vax = VaccinationRecord(
      id: 'v1',
      petId: 'p1',
      vaccineName: 'Rabies',
      dateGiven: DateTime.now().subtract(const Duration(days: 360)),
      nextDueDate: dueSoon,
      vetName: 'Dr. Nair',
    );
    final items = ReminderEngine().computeUpcoming(
      pets: [pet],
      vaccinations: [vax, vax],
      dewormings: const [],
    );
    expect(items.length, 1);
    expect(items.first.title, 'Rabies booster');
  });

  test('share link token can be revoked', () {
    final link = ShareLinkService().createLink(petId: 'p1');
    expect(link.isActive, isTrue);
    expect(link.revoke().isActive, isFalse);
  });

  test('exports valid ICS calendar snippet', () {
    final ics = IcsExportService.buildBoosterEvent(
      uid: 'u1',
      petName: 'Bella',
      title: 'Rabies booster',
      dueDate: DateTime(2027, 1, 15),
    );
    expect(ics, contains('BEGIN:VCALENDAR'));
    expect(ics, contains('DTSTART;VALUE=DATE:20270115'));
  });

  test('seed data includes a critical allergy and due-soon boosters', () {
    final allergies = SeedData.allergies();
    expect(allergies.any((a) => a.isCritical), isTrue);
    final reminders = ReminderEngine().computeUpcoming(
      pets: SeedData.pets(),
      vaccinations: SeedData.vaccinations(),
      dewormings: SeedData.dewormings(),
    );
    expect(reminders, isNotEmpty);
    expect(reminders.any((r) => r.daysRemaining <= 7), isTrue);
  });

  test('provider seeds demo data on first run and persists it offline', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = PetRepository();
    await repo.init();
    final provider = PetHealthProvider(repo);
    await provider.loadAll();

    expect(provider.pets.length, 3);
    expect(provider.criticalAllergiesFor('pet-bella').length, 1);
    expect(provider.overallStatus('pet-bella'), ComplianceStatus.dueSoon);

    final reloaded = PetHealthProvider(repo);
    await reloaded.loadAll();
    expect(reloaded.pets.length, 3);
    expect(reloaded.vaccinesFor('pet-bella').length, 1);
  });
}
