import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/allergy.dart';
import '../models/deworming.dart';
import '../models/medical_record.dart';
import '../models/pet.dart';
import '../models/vaccination.dart';
import '../models/vet_note.dart';

class PetRepository {
  static const _petsKey = 'php_pets_v1';
  static const _vaccinesKey = 'php_vaccines_v1';
  static const _dewormingKey = 'php_deworming_v1';
  static const _historyKey = 'php_history_v1';
  static const _allergiesKey = 'php_allergies_v1';
  static const _notesKey = 'php_notes_v1';
  static const _seededKey = 'php_seeded_demo_v1';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  bool get hasSeededDemo => _prefs.getBool(_seededKey) ?? false;
  Future<void> markSeededDemo() => _prefs.setBool(_seededKey, true);

  List<Pet> loadPets() => _decodeList(_petsKey, Pet.fromJson);
  Future<void> savePets(List<Pet> items) =>
      _encodeList(_petsKey, items.map((e) => e.toJson()).toList());

  List<VaccinationRecord> loadVaccinations() =>
      _decodeList(_vaccinesKey, VaccinationRecord.fromJson);
  Future<void> saveVaccinations(List<VaccinationRecord> items) =>
      _encodeList(_vaccinesKey, items.map((e) => e.toJson()).toList());

  List<DewormingRecord> loadDewormings() =>
      _decodeList(_dewormingKey, DewormingRecord.fromJson);
  Future<void> saveDewormings(List<DewormingRecord> items) =>
      _encodeList(_dewormingKey, items.map((e) => e.toJson()).toList());

  List<MedicalRecord> loadHistory() =>
      _decodeList(_historyKey, MedicalRecord.fromJson);
  Future<void> saveHistory(List<MedicalRecord> items) =>
      _encodeList(_historyKey, items.map((e) => e.toJson()).toList());

  List<AllergyRecord> loadAllergies() =>
      _decodeList(_allergiesKey, AllergyRecord.fromJson);
  Future<void> saveAllergies(List<AllergyRecord> items) =>
      _encodeList(_allergiesKey, items.map((e) => e.toJson()).toList());

  List<VetNote> loadVetNotes() => _decodeList(_notesKey, VetNote.fromJson);
  Future<void> saveVetNotes(List<VetNote> items) =>
      _encodeList(_notesKey, items.map((e) => e.toJson()).toList());

  List<T> _decodeList<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> _encodeList(String key, List<Map<String, dynamic>> data) =>
      _prefs.setString(key, jsonEncode(data));
}
