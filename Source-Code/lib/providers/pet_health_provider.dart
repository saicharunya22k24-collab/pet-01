import 'package:flutter/foundation.dart';
import '../extensions/pet_health_extensions.dart';
import '../models/allergy.dart';
import '../models/deworming.dart';
import '../models/medical_record.dart';
import '../models/pet.dart';
import '../models/vaccination.dart';
import '../models/vet_note.dart';
import '../repositories/pet_repository.dart';
import '../services/seed_data.dart';
import '../services/share_link_service.dart';

class PetHealthProvider extends ChangeNotifier {
  final PetRepository _repo;
  final ShareLinkService _shareService = ShareLinkService();

  PetHealthProvider(this._repo);

  List<Pet> _pets = [];
  List<VaccinationRecord> _vaccinations = [];
  List<DewormingRecord> _dewormings = [];
  List<MedicalRecord> _medicalHistory = [];
  List<AllergyRecord> _allergies = [];
  List<VetNote> _vetNotes = [];
  final Map<String, ShareLink> _activeLinks = {};

  List<Pet> get pets => _pets.where((p) => !p.isDeleted).toList();

  Future<void> loadAll() async {
    _pets = _repo.loadPets();
    _vaccinations = _repo.loadVaccinations();
    _dewormings = _repo.loadDewormings();
    _medicalHistory = _repo.loadHistory();
    _allergies = _repo.loadAllergies();
    _vetNotes = _repo.loadVetNotes();
    if (_pets.isEmpty && !_repo.hasSeededDemo) {
      await loadDemoData();
      return;
    }
    notifyListeners();
  }

  Future<void> loadDemoData() async {
    _pets = SeedData.pets();
    _vaccinations = SeedData.vaccinations();
    _dewormings = SeedData.dewormings();
    _allergies = SeedData.allergies();
    _medicalHistory = SeedData.history();
    _vetNotes = SeedData.vetNotes();
    await _persistAll();
    await _repo.markSeededDemo();
    notifyListeners();
  }

  Future<void> _persistAll() async {
    await _repo.savePets(_pets);
    await _repo.saveVaccinations(_vaccinations);
    await _repo.saveDewormings(_dewormings);
    await _repo.saveHistory(_medicalHistory);
    await _repo.saveAllergies(_allergies);
    await _repo.saveVetNotes(_vetNotes);
  }

  Pet? petById(String id) {
    for (final p in pets) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> addPet(Pet pet) async {
    _pets.add(pet);
    await _repo.savePets(_pets);
    notifyListeners();
  }

  Future<void> softDeletePet(String petId) async {
    final idx = _pets.indexWhere((p) => p.id == petId);
    if (idx == -1) return;
    _pets[idx] = _pets[idx].copyWith(isDeleted: true);
    await _repo.savePets(_pets);
    notifyListeners();
  }

  Future<void> addVaccination(VaccinationRecord record) async {
    _vaccinations.add(record);
    await _repo.saveVaccinations(_vaccinations);
    notifyListeners();
  }

  Future<void> snoozeVaccination(String recordId, int days) async {
    final idx = _vaccinations.indexWhere((v) => v.id == recordId);
    if (idx == -1) return;
    final current = _vaccinations[idx];
    _vaccinations[idx] = current.copyWith(
      nextDueDate: current.nextDueDate.add(Duration(days: days)),
    );
    await _repo.saveVaccinations(_vaccinations);
    notifyListeners();
  }

  Future<void> completeVaccination(String recordId, {int boosterDays = 365}) async {
    final idx = _vaccinations.indexWhere((v) => v.id == recordId);
    if (idx == -1) return;
    final today = DateTime.now();
    _vaccinations[idx] = _vaccinations[idx].copyWith(
      dateGiven: today,
      nextDueDate: today.add(Duration(days: boosterDays)),
    );
    await _repo.saveVaccinations(_vaccinations);
    notifyListeners();
  }

  Future<void> addDeworming(DewormingRecord record) async {
    _dewormings.add(record);
    await _repo.saveDewormings(_dewormings);
    notifyListeners();
  }

  Future<void> snoozeDeworming(String recordId, int days) async {
    final idx = _dewormings.indexWhere((d) => d.id == recordId);
    if (idx == -1) return;
    final current = _dewormings[idx];
    _dewormings[idx] = current.copyWith(
      nextDueDate: current.nextDueDate.add(Duration(days: days)),
    );
    await _repo.saveDewormings(_dewormings);
    notifyListeners();
  }

  Future<void> completeDeworming(String recordId) async {
    final idx = _dewormings.indexWhere((d) => d.id == recordId);
    if (idx == -1) return;
    final current = _dewormings[idx];
    final today = DateTime.now();
    _dewormings[idx] = current.copyWith(
      dateGiven: today,
      nextDueDate: today.add(Duration(days: current.frequencyDays)),
    );
    await _repo.saveDewormings(_dewormings);
    notifyListeners();
  }

  Future<void> addAllergy(AllergyRecord allergy) async {
    _allergies.add(allergy);
    await _repo.saveAllergies(_allergies);
    notifyListeners();
  }

  Future<void> addMedicalRecord(MedicalRecord record) async {
    _medicalHistory.add(record);
    await _repo.saveHistory(_medicalHistory);
    notifyListeners();
  }

  Future<void> addVetNote(VetNote note) async {
    _vetNotes.add(note);
    await _repo.saveVetNotes(_vetNotes);
    notifyListeners();
  }

  ShareLink createOrRotateShareLink(
    String petId, {
    Duration ttl = const Duration(days: 7),
  }) {
    final link = _shareService.createLink(petId: petId, ttl: ttl);
    _activeLinks[petId] = link;
    notifyListeners();
    return link;
  }

  ShareLink? activeShareLink(String petId) {
    final link = _activeLinks[petId];
    return (link != null && link.isActive) ? link : null;
  }

  void revokeShareLink(String petId) {
    final link = _activeLinks[petId];
    if (link == null) return;
    _activeLinks[petId] = link.revoke();
    notifyListeners();
  }

  List<VaccinationRecord> vaccinesFor(String petId) => _vaccinations
      .where((v) => v.petId == petId)
      .toList()
    ..sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));

  List<DewormingRecord> dewormingsFor(String petId) => _dewormings
      .where((d) => d.petId == petId)
      .toList()
    ..sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));

  List<AllergyRecord> allergiesFor(String petId) =>
      _allergies.where((a) => a.petId == petId).toList();

  List<AllergyRecord> criticalAllergiesFor(String petId) =>
      allergiesFor(petId).where((a) => a.isCritical).toList();

  List<MedicalRecord> historyFor(String petId) =>
      _medicalHistory.where((m) => m.petId == petId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  List<VetNote> vetNotesFor(String petId, {bool includePrivate = true}) =>
      _vetNotes
          .where((n) => n.petId == petId && (includePrivate || !n.isPrivate))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  ComplianceStatus overallStatus(String petId) {
    final vs = vaccinesFor(petId).map((v) => v.status);
    final ds = dewormingsFor(petId).map((d) => d.status);
    final all = [...vs, ...ds];
    if (all.contains(ComplianceStatus.overdue)) return ComplianceStatus.overdue;
    if (all.contains(ComplianceStatus.dueSoon)) return ComplianceStatus.dueSoon;
    return ComplianceStatus.upToDate;
  }
}
