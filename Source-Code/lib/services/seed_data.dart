import '../models/allergy.dart';
import '../models/deworming.dart';
import '../models/medical_record.dart';
import '../models/pet.dart';
import '../models/vaccination.dart';
import '../models/vet_note.dart';

class SeedData {
  static List<Pet> pets() => [
        Pet(
          id: 'pet-bella',
          name: 'Bella',
          species: PetSpecies.dog,
          breed: 'Golden Retriever',
          dateOfBirth: DateTime(2019, 4, 12),
          weightKg: 29.4,
          microchipNumber: '985112004567891',
          microchipRegistry: 'PetLink',
          ownerName: 'Priya Sharma',
          ownerPhone: '+91 98765 43210',
          primaryVetName: 'Dr. Nair',
          primaryVetPhone: '+91 98765 11122',
        ),
        Pet(
          id: 'pet-max',
          name: 'Max',
          species: PetSpecies.dog,
          breed: 'Beagle',
          dateOfBirth: DateTime(2025, 8, 10),
          weightKg: 8.6,
          microchipNumber: '985112009998877',
          microchipRegistry: 'AKC Reunite',
          ownerName: 'Priya Sharma',
          ownerPhone: '+91 98765 43210',
          primaryVetName: 'Dr. Nair',
          primaryVetPhone: '+91 98765 11122',
        ),
        Pet(
          id: 'pet-milo',
          name: 'Milo',
          species: PetSpecies.cat,
          breed: 'Domestic Shorthair',
          dateOfBirth: DateTime(2023, 8, 5),
          weightKg: 4.3,
          microchipNumber: '900164001234567',
          microchipRegistry: 'HomeAgain',
          ownerName: 'Priya Sharma',
          ownerPhone: '+91 98765 43210',
          primaryVetName: 'Dr. Nair',
          primaryVetPhone: '+91 98765 11122',
        ),
      ];

  static List<VaccinationRecord> vaccinations() => [
        VaccinationRecord(
          id: 'vax-1',
          petId: 'pet-bella',
          vaccineName: 'Rabies',
          dateGiven: DateTime.now().subtract(const Duration(days: 358)),
          nextDueDate: DateTime.now().add(const Duration(days: 7)),
          batchNumber: 'RB-2025-88A',
          vetName: 'Dr. Nair',
          clinicName: 'Paws & Care Clinic',
        ),
        VaccinationRecord(
          id: 'vax-2',
          petId: 'pet-max',
          vaccineName: 'DHPP / DAPP',
          dateGiven: DateTime.now().subtract(const Duration(days: 185)),
          nextDueDate: DateTime.now().add(const Duration(days: 5)),
          batchNumber: 'DH-2026-14C',
          vetName: 'Dr. Nair',
          clinicName: 'Paws & Care Clinic',
        ),
        VaccinationRecord(
          id: 'vax-3',
          petId: 'pet-milo',
          vaccineName: 'FVRCP',
          dateGiven: DateTime.now().subtract(const Duration(days: 120)),
          nextDueDate: DateTime.now().add(const Duration(days: 245)),
          batchNumber: 'FV-2026-02K',
          vetName: 'Dr. Nair',
          clinicName: 'Paws & Care Clinic',
        ),
      ];

  static List<DewormingRecord> dewormings() => [
        DewormingRecord.autoDue(
          id: 'dew-1',
          petId: 'pet-bella',
          productName: 'Drontal Plus',
          activeIngredient: 'Praziquantel / Pyrantel',
          dateGiven: DateTime.now().subtract(const Duration(days: 80)),
          weightKgAtDose: 29.4,
          dosage: '3 tablets',
          frequencyDays: 90,
        ),
        DewormingRecord.autoDue(
          id: 'dew-2',
          petId: 'pet-max',
          productName: 'Milbemax Puppy',
          activeIngredient: 'Milbemycin / Praziquantel',
          dateGiven: DateTime.now().subtract(const Duration(days: 32)),
          weightKgAtDose: 8.6,
          dosage: '1 tablet',
          frequencyDays: 30,
        ),
      ];

  static List<AllergyRecord> allergies() => const [
        AllergyRecord(
          id: 'alg-1',
          petId: 'pet-bella',
          allergen: 'Penicillin',
          severity: AllergySeverity.anaphylactic,
          reaction: 'Facial swelling and breathing distress',
          emergencyAction: 'Seek immediate emergency vet care; do NOT administer.',
        ),
      ];

  static List<MedicalRecord> history() => [
        MedicalRecord(
          id: 'med-1',
          petId: 'pet-bella',
          category: MedicalCategory.visit,
          title: 'Annual Wellness Exam',
          date: DateTime.now().subtract(const Duration(days: 60)),
          vetName: 'Dr. Nair',
          summary: 'Healthy coat and heart rate. Maintain joint supplement.',
        ),
      ];

  static List<VetNote> vetNotes() => [
        VetNote(
          id: 'note-1',
          petId: 'pet-bella',
          createdAt: DateTime.now().subtract(const Duration(days: 60)),
          author: 'Dr. Nair',
          content: 'Prefers calm boarding spaces; keep away from loud kennels.',
          isPrivate: false,
          tags: const ['boarding', 'behavior'],
        ),
        VetNote(
          id: 'note-2',
          petId: 'pet-bella',
          createdAt: DateTime.now().subtract(const Duration(days: 10)),
          author: 'Owner',
          content: 'Follow up on insurance renewal next month.',
          isPrivate: true,
          tags: const ['admin'],
        ),
      ];
}
