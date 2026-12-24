# 30 Prompts & Starter Code — Digital Pet Health Record & Passport PDF (Flutter)

> **Project Goal:** A digital health record app for pets storing vaccination certificates, deworming dates, medical history, allergies, microchip number, and vet notes. Owners get automatic booster reminders and can generate a shareable Passport PDF for boarding, travel, or emergency veterinary visits.
>
> **Workspace Note:** Tailored for the Flutter template in `Common-Template/Source-Code/` (Material 3, offline-first, light + dark theme). These snippets are starter/reference implementations—`Common-Template/Source-Code/` has not been scaffolded yet.

---

## Table of Contents
1. [Setup, Planning & Architecture (Prompts 1–5)](#1-setup-planning--architecture-prompts-15)
2. [Data Models & Dart Extensions (Prompts 6–10)](#2-data-models--dart-extensions-prompts-610)
3. [Persistence, Validation & File Storage (Prompts 11–15)](#3-persistence-validation--file-storage-prompts-1115)
4. [UI Screens & Widgets (Prompts 16–20)](#4-ui-screens--widgets-prompts-1620)
5. [Booster Reminders & Notifications (Prompts 21–24)](#5-booster-reminders--notifications-prompts-2124)
6. [Shareable Passport PDF, Security & Testing (Prompts 25–30)](#6-shareable-passport-pdf-security--testing-prompts-2530)

---

## 1. Setup, Planning & Architecture (Prompts 1–5)

### Prompt 1 — Scaffold the Flutter Project
> **Prompt:** Create a Flutter project inside `Common-Template/Source-Code/` named `pet_health_passport` with Android and Web platforms enabled, configured for Material 3 offline-first development.

```powershell
cd Common-Template\Source-Code
flutter create . --project-name pet_health_passport --org com.example --platforms=android,web
flutter pub get
```

### Prompt 2 — Recommended Dependencies (`pubspec.yaml`)
> **Prompt:** Add Flutter packages for state management, local storage, PDF generation, QR codes, file picking, sharing, local notifications, and date formatting.

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.2
  shared_preferences: ^2.3.2
  sqflite: ^2.3.3+1
  path_provider: ^2.1.4
  path: ^1.9.0
  file_picker: ^8.1.2
  image_picker: ^1.1.2
  pdf: ^3.11.1
  printing: ^5.13.3
  share_plus: ^10.0.2
  intl: ^0.19.0
  uuid: ^4.5.1
  flutter_local_notifications: ^17.2.3
  timezone: ^0.9.4
  qr_flutter: ^4.1.0
```

### Prompt 3 — App Architecture Folder Skeleton
> **Prompt:** Create a clean feature-first folder structure under `Source-Code/lib/` covering theme, models, extensions, services, repositories, providers, screens, and widgets.

```text
lib/
├── main.dart
├── app.dart
├── theme/
│   └── app_theme.dart
├── models/
│   ├── pet.dart
│   ├── vaccination.dart
│   ├── deworming.dart
│   ├── medical_record.dart
│   ├── allergy.dart
│   └── vet_note.dart
├── extensions/
│   └── pet_health_extensions.dart
├── services/
│   ├── microchip_validator.dart
│   ├── reminder_engine.dart
│   ├── notification_service.dart
│   ├── attachment_service.dart
│   ├── passport_pdf_service.dart
│   └── share_link_service.dart
├── repositories/
│   └── pet_repository.dart
├── providers/
│   └── pet_health_provider.dart
├── screens/
│   ├── home_shell.dart
│   ├── dashboard_screen.dart
│   ├── pet_profile_screen.dart
│   ├── reminders_screen.dart
│   ├── passport_screen.dart
│   └── onboarding_screen.dart
└── widgets/
    ├── pet_card.dart
    ├── allergy_banner.dart
    ├── timeline_tile.dart
    └── empty_state.dart
```

### Prompt 4 — Material 3 Light & Dark Theme
> **Prompt:** Build a trustworthy, accessible Material 3 theme (`app_theme.dart`) with semantic colors for up-to-date, due-soon, overdue vaccines, and critical allergy alerts.

```dart
import 'package:flutter/material.dart';

class AppColors {
  static const seed = Color(0xFF0F766E); // Calm veterinary teal
  static const safe = Color(0xFF15803D);
  static const dueSoon = Color(0xFFD97706);
  static const overdue = Color(0xFFDC2626);
  static const criticalAllergy = Color(0xFF991B1B);
}

class AppTheme {
  static ThemeData light() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.seed,
          brightness: Brightness.light,
        ),
        cardTheme: CardTheme(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
        ),
      );

  static ThemeData dark() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.seed,
          brightness: Brightness.dark,
        ),
        cardTheme: CardTheme(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFF334155)),
          ),
        ),
      );
}
```

### Prompt 5 — App Entry Point & Multi-Provider Wiring
> **Prompt:** Wire up `main.dart` and `app.dart` with `ChangeNotifierProvider`, Material 3 theme switching, and offline-first data initialization.

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/pet_health_provider.dart';
import 'repositories/pet_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = PetRepository();
  await repo.init();

  runApp(
    ChangeNotifierProvider(
      create: (_) => PetHealthProvider(repo)..loadAll(),
      child: const PetHealthApp(),
    ),
  );
}

// lib/app.dart
import 'package:flutter/material.dart';
import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

class PetHealthApp extends StatelessWidget {
  const PetHealthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pet Health Passport',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const HomeShell(),
    );
  }
}
```

---

## 2. Data Models & Dart Extensions (Prompts 6–10)

### Prompt 6 — Pet Identity & Microchip Model
> **Prompt:** Create the `Pet` model storing identity details, species, breed, date of birth, weight, photo path, microchip number, microchip registry, owner phone, and primary vet contact.

```dart
// lib/models/pet.dart
enum PetSpecies { dog, cat, rabbit, bird, exotic }

class Pet {
  final String id;
  final String name;
  final PetSpecies species;
  final String breed;
  final DateTime dateOfBirth;
  final double weightKg;
  final String? photoPath;
  final String? microchipNumber;
  final String? microchipRegistry;
  final String ownerName;
  final String ownerPhone;
  final String? primaryVetName;
  final String? primaryVetPhone;
  final bool isDeleted;

  const Pet({
    required this.id,
    required this.name,
    required this.species,
    required this.breed,
    required this.dateOfBirth,
    required this.weightKg,
    this.photoPath,
    this.microchipNumber,
    this.microchipRegistry,
    required this.ownerName,
    required this.ownerPhone,
    this.primaryVetName,
    this.primaryVetPhone,
    this.isDeleted = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'species': species.name,
        'breed': breed,
        'dateOfBirth': dateOfBirth.toIso8601String(),
        'weightKg': weightKg,
        'photoPath': photoPath,
        'microchipNumber': microchipNumber,
        'microchipRegistry': microchipRegistry,
        'ownerName': ownerName,
        'ownerPhone': ownerPhone,
        'primaryVetName': primaryVetName,
        'primaryVetPhone': primaryVetPhone,
        'isDeleted': isDeleted,
      };

  factory Pet.fromJson(Map<String, dynamic> json) => Pet(
        id: json['id'] as String,
        name: json['name'] as String,
        species: PetSpecies.values.byName(json['species'] as String),
        breed: json['breed'] as String,
        dateOfBirth: DateTime.parse(json['dateOfBirth'] as String),
        weightKg: (json['weightKg'] as num).toDouble(),
        photoPath: json['photoPath'] as String?,
        microchipNumber: json['microchipNumber'] as String?,
        microchipRegistry: json['microchipRegistry'] as String?,
        ownerName: json['ownerName'] as String,
        ownerPhone: json['ownerPhone'] as String,
        primaryVetName: json['primaryVetName'] as String?,
        primaryVetPhone: json['primaryVetPhone'] as String?,
        isDeleted: (json['isDeleted'] as bool?) ?? false,
      );
}
```

### Prompt 7 — Vaccination Certificate Model
> **Prompt:** Create the `VaccinationRecord` model storing vaccine name, date given, booster due date, batch/lot number, clinic/vet name, license number, and attached certificate path.

```dart
// lib/models/vaccination.dart
class VaccinationRecord {
  final String id;
  final String petId;
  final String vaccineName;
  final DateTime dateGiven;
  final DateTime nextDueDate;
  final String? batchNumber;
  final String vetName;
  final String? vetLicense;
  final String? clinicName;
  final String? certificatePath;
  final String? notes;

  const VaccinationRecord({
    required this.id,
    required this.petId,
    required this.vaccineName,
    required this.dateGiven,
    required this.nextDueDate,
    this.batchNumber,
    required this.vetName,
    this.vetLicense,
    this.clinicName,
    this.certificatePath,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'petId': petId,
        'vaccineName': vaccineName,
        'dateGiven': dateGiven.toIso8601String(),
        'nextDueDate': nextDueDate.toIso8601String(),
        'batchNumber': batchNumber,
        'vetName': vetName,
        'vetLicense': vetLicense,
        'clinicName': clinicName,
        'certificatePath': certificatePath,
        'notes': notes,
      };

  factory VaccinationRecord.fromJson(Map<String, dynamic> json) =>
      VaccinationRecord(
        id: json['id'] as String,
        petId: json['petId'] as String,
        vaccineName: json['vaccineName'] as String,
        dateGiven: DateTime.parse(json['dateGiven'] as String),
        nextDueDate: DateTime.parse(json['nextDueDate'] as String),
        batchNumber: json['batchNumber'] as String?,
        vetName: json['vetName'] as String,
        vetLicense: json['vetLicense'] as String?,
        clinicName: json['clinicName'] as String?,
        certificatePath: json['certificatePath'] as String?,
        notes: json['notes'] as String?,
      );
}
```

### Prompt 8 — Deworming Record Model with Auto Next-Due
> **Prompt:** Build the `DewormingRecord` model capturing product name, active ingredient, weight at dose time, dose given, frequency in days, and auto-computed next due date.

```dart
// lib/models/deworming.dart
class DewormingRecord {
  final String id;
  final String petId;
  final String productName;
  final String? activeIngredient;
  final DateTime dateGiven;
  final double weightKgAtDose;
  final String dosage;
  final int frequencyDays; // e.g., 30 (monthly), 90 (quarterly)
  final DateTime nextDueDate;

  const DewormingRecord({
    required this.id,
    required this.petId,
    required this.productName,
    this.activeIngredient,
    required this.dateGiven,
    required this.weightKgAtDose,
    required this.dosage,
    required this.frequencyDays,
    required this.nextDueDate,
  });

  factory DewormingRecord.autoDue({
    required String id,
    required String petId,
    required String productName,
    String? activeIngredient,
    required DateTime dateGiven,
    required double weightKgAtDose,
    required String dosage,
    required int frequencyDays,
  }) =>
      DewormingRecord(
        id: id,
        petId: petId,
        productName: productName,
        activeIngredient: activeIngredient,
        dateGiven: dateGiven,
        weightKgAtDose: weightKgAtDose,
        dosage: dosage,
        frequencyDays: frequencyDays,
        nextDueDate: dateGiven.add(Duration(days: frequencyDays)),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'petId': petId,
        'productName': productName,
        'activeIngredient': activeIngredient,
        'dateGiven': dateGiven.toIso8601String(),
        'weightKgAtDose': weightKgAtDose,
        'dosage': dosage,
        'frequencyDays': frequencyDays,
        'nextDueDate': nextDueDate.toIso8601String(),
      };

  factory DewormingRecord.fromJson(Map<String, dynamic> json) =>
      DewormingRecord(
        id: json['id'] as String,
        petId: json['petId'] as String,
        productName: json['productName'] as String,
        activeIngredient: json['activeIngredient'] as String?,
        dateGiven: DateTime.parse(json['dateGiven'] as String),
        weightKgAtDose: (json['weightKgAtDose'] as num).toDouble(),
        dosage: json['dosage'] as String,
        frequencyDays: json['frequencyDays'] as int,
        nextDueDate: DateTime.parse(json['nextDueDate'] as String),
      );
}
```

### Prompt 9 — Medical History, Allergies & Vet Notes Models
> **Prompt:** Define `MedicalRecord`, `AllergyRecord` (with severity levels), and `VetNote` models with JSON serialization.

```dart
// lib/models/medical_record.dart
enum MedicalCategory { visit, diagnosis, surgery, medication, labResult }

class MedicalRecord {
  final String id;
  final String petId;
  final MedicalCategory category;
  final String title;
  final DateTime date;
  final String? vetName;
  final String summary;
  final String? attachmentPath;

  const MedicalRecord({
    required this.id,
    required this.petId,
    required this.category,
    required this.title,
    required this.date,
    this.vetName,
    required this.summary,
    this.attachmentPath,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'petId': petId,
        'category': category.name,
        'title': title,
        'date': date.toIso8601String(),
        'vetName': vetName,
        'summary': summary,
        'attachmentPath': attachmentPath,
      };
}

// lib/models/allergy.dart
enum AllergySeverity { mild, moderate, severe, anaphylactic }

class AllergyRecord {
  final String id;
  final String petId;
  final String allergen;
  final AllergySeverity severity;
  final String reaction;
  final String? emergencyAction;

  const AllergyRecord({
    required this.id,
    required this.petId,
    required this.allergen,
    required this.severity,
    required this.reaction,
    this.emergencyAction,
  });

  bool get isCritical =>
      severity == AllergySeverity.severe ||
      severity == AllergySeverity.anaphylactic;
}

// lib/models/vet_note.dart
class VetNote {
  final String id;
  final String petId;
  final DateTime createdAt;
  final String author;
  final String content;
  final bool isPrivate; // Excluded from Boarding/Travel PDF if true
  final List<String> tags;

  const VetNote({
    required this.id,
    required this.petId,
    required this.createdAt,
    required this.author,
    required this.content,
    this.isPrivate = false,
    this.tags = const [],
  });
}
```

### Prompt 10 — Dart Extension Methods for Pet Health Helpers
> **Prompt:** Create a dedicated Dart `extension` file (`pet_health_extensions.dart`) providing reusable helpers for pet age formatting, microchip display formatting, vaccine/deworming due status, severity colors, and clean date strings.

```dart
// lib/extensions/pet_health_extensions.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/allergy.dart';
import '../models/deworming.dart';
import '../models/pet.dart';
import '../models/vaccination.dart';
import '../theme/app_theme.dart';

enum ComplianceStatus { upToDate, dueSoon, overdue }

extension PetDisplayX on Pet {
  String get ageLabel {
    final now = DateTime.now();
    int years = now.year - dateOfBirth.year;
    int months = now.month - dateOfBirth.month;
    if (now.day < dateOfBirth.day) months--;
    if (months < 0) {
      years--;
      months += 12;
    }
    if (years <= 0) return '$months mo';
    if (months == 0) return '$years yr';
    return '$years yr $months mo';
  }

  String get formattedMicrochip {
    final raw = (microchipNumber ?? '').replaceAll(RegExp(r'\s+'), '');
    if (raw.isEmpty) return 'Not microchipped';
    final buf = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      if (i > 0 && i % 3 == 0) buf.write(' ');
      buf.write(raw[i]);
    }
    return buf.toString();
  }
}

extension DateTimeHealthX on DateTime {
  String get shortDate => DateFormat('dd MMM yyyy').format(this);

  int get daysFromToday {
    final today = DateTime.now();
    final a = DateTime(today.year, today.month, today.day);
    final b = DateTime(year, month, day);
    return b.difference(a).inDays;
  }

  ComplianceStatus get dueStatus {
    final days = daysFromToday;
    if (days < 0) return ComplianceStatus.overdue;
    if (days <= 30) return ComplianceStatus.dueSoon;
    return ComplianceStatus.upToDate;
  }
}

extension VaccinationStatusX on VaccinationRecord {
  ComplianceStatus get status => nextDueDate.dueStatus;

  String get statusLabel {
    final days = nextDueDate.daysFromToday;
    if (days < 0) return 'Overdue by ${days.abs()}d';
    if (days == 0) return 'Due today';
    if (days <= 30) return 'Due in ${days}d';
    return 'Up to date';
  }
}

extension DewormingStatusX on DewormingRecord {
  ComplianceStatus get status => nextDueDate.dueStatus;
}

extension ComplianceColorX on ComplianceStatus {
  Color get color => switch (this) {
        ComplianceStatus.upToDate => AppColors.safe,
        ComplianceStatus.dueSoon => AppColors.dueSoon,
        ComplianceStatus.overdue => AppColors.overdue,
      };
}

extension AllergySeverityX on AllergySeverity {
  Color get badgeColor => switch (this) {
        AllergySeverity.mild => const Color(0xFF0284C7),
        AllergySeverity.moderate => AppColors.dueSoon,
        AllergySeverity.severe => AppColors.overdue,
        AllergySeverity.anaphylactic => AppColors.criticalAllergy,
      };

  String get label => name.toUpperCase();
}
```

---

## 3. Persistence, Validation & File Storage (Prompts 11–15)

### Prompt 11 — ISO 11784/11785 Microchip Validator
> **Prompt:** Validate 15-digit ISO microchip numbers plus legacy 9- and 10-digit alphanumeric chips and return clear user-friendly error messages.

```dart
// lib/services/microchip_validator.dart
class MicrochipValidator {
  static final _iso15 = RegExp(r'^\d{15}$');
  static final _legacy10 = RegExp(r'^[A-Za-z0-9]{10}$');
  static final _legacy9 = RegExp(r'^\d{9}$');

  static String? validate(String? input) {
    final value = (input ?? '').replaceAll(RegExp(r'[\s-]'), '').trim();
    if (value.isEmpty) return null; // Optional field
    if (_iso15.hasMatch(value) ||
        _legacy10.hasMatch(value) ||
        _legacy9.hasMatch(value)) {
      return null;
    }
    return 'Enter a valid 15-digit ISO or 9/10-character legacy microchip ID';
  }

  static String normalize(String input) =>
      input.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();
}
```

### Prompt 12 — Offline-First Local Repository
> **Prompt:** Build `PetRepository` to persist pets and health records locally as JSON (offline-first, no login required), ready to swap with SQLite or a REST backend later.

```dart
// lib/repositories/pet_repository.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pet.dart';
import '../models/vaccination.dart';
import '../models/deworming.dart';

class PetRepository {
  static const _petsKey = 'php_pets_v1';
  static const _vaccinesKey = 'php_vaccines_v1';
  static const _dewormingKey = 'php_deworming_v1';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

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
```

### Prompt 13 — State Management Provider (`PetHealthProvider`)
> **Prompt:** Create a `ChangeNotifier` managing multi-pet CRUD, soft deletes, vaccinations, deworming, allergies, and computed booster summaries.

```dart
// lib/providers/pet_health_provider.dart
import 'package:flutter/foundation.dart';
import '../extensions/pet_health_extensions.dart';
import '../models/allergy.dart';
import '../models/deworming.dart';
import '../models/medical_record.dart';
import '../models/pet.dart';
import '../models/vaccination.dart';
import '../models/vet_note.dart';
import '../repositories/pet_repository.dart';

class PetHealthProvider extends ChangeNotifier {
  final PetRepository _repo;
  PetHealthProvider(this._repo);

  List<Pet> _pets = [];
  List<VaccinationRecord> _vaccinations = [];
  List<DewormingRecord> _dewormings = [];
  final List<MedicalRecord> _medicalHistory = [];
  final List<AllergyRecord> _allergies = [];
  final List<VetNote> _vetNotes = [];

  List<Pet> get pets => _pets.where((p) => !p.isDeleted).toList();

  void loadAll() {
    _pets = _repo.loadPets();
    _vaccinations = _repo.loadVaccinations();
    _dewormings = _repo.loadDewormings();
    notifyListeners();
  }

  Future<void> addPet(Pet pet) async {
    _pets.add(pet);
    await _repo.savePets(_pets);
    notifyListeners();
  }

  Future<void> addVaccination(VaccinationRecord record) async {
    _vaccinations.add(record);
    await _repo.saveVaccinations(_vaccinations);
    notifyListeners();
  }

  Future<void> addDeworming(DewormingRecord record) async {
    _dewormings.add(record);
    await _repo.saveDewormings(_dewormings);
    notifyListeners();
  }

  void addAllergy(AllergyRecord allergy) {
    _allergies.add(allergy);
    notifyListeners();
  }

  void addMedicalRecord(MedicalRecord record) {
    _medicalHistory.add(record);
    notifyListeners();
  }

  void addVetNote(VetNote note) {
    _vetNotes.add(note);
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
```

### Prompt 14 — Certificate Upload & File Sanitization Service
> **Prompt:** Implement `AttachmentService` to pick PDF/JPG/PNG vaccination certificates up to 10 MB, verify extensions/size, and save them under app documents storage with sanitized filenames.

```dart
// lib/services/attachment_service.dart
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class AttachmentService {
  static const maxBytes = 10 * 1024 * 1024; // 10 MB
  static const allowedExtensions = ['pdf', 'jpg', 'jpeg', 'png'];

  Future<String?> pickAndSaveCertificate(String petId) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
      withData: false,
    );
    if (result == null || result.files.single.path == null) return null;

    final picked = File(result.files.single.path!);
    final size = await picked.length();
    if (size > maxBytes) {
      throw Exception('Certificate file must be 10 MB or smaller.');
    }

    final ext = p.extension(picked.path).toLowerCase().replaceFirst('.', '');
    if (!allowedExtensions.contains(ext)) {
      throw Exception('Unsupported file type: .$ext');
    }

    final docs = await getApplicationDocumentsDirectory();
    final safePetDir = Directory(p.join(docs.path, 'certificates', petId));
    await safePetDir.create(recursive: true);

    final fileName = '${const Uuid().v4()}.$ext';
    final dest = await picked.copy(p.join(safePetDir.path, fileName));
    return dest.path;
  }
}
```

### Prompt 15 — Default Vaccination Schedule Templates
> **Prompt:** Seed species-specific vaccine templates (dogs and cats) that suggest default booster intervals while allowing owners and vets to override dates.

```dart
// lib/services/vaccine_templates.dart
import '../models/pet.dart';

class VaccineTemplate {
  final String name;
  final int defaultBoosterDays;
  final bool requiredForTravel;

  const VaccineTemplate(
    this.name,
    this.defaultBoosterDays, {
    this.requiredForTravel = false,
  });
}

class VaccineTemplates {
  static List<VaccineTemplate> forSpecies(PetSpecies species) =>
      switch (species) {
        PetSpecies.dog => const [
            VaccineTemplate('Rabies', 365, requiredForTravel: true),
            VaccineTemplate('DHPP / DAPP', 365),
            VaccineTemplate('Bordetella (Kennel Cough)', 180),
            VaccineTemplate('Leptospirosis', 365),
            VaccineTemplate('Canine Influenza', 365),
          ],
        PetSpecies.cat => const [
            VaccineTemplate('Rabies', 365, requiredForTravel: true),
            VaccineTemplate('FVRCP', 365),
            VaccineTemplate('FeLV', 365),
          ],
        PetSpecies.rabbit => const [
            VaccineTemplate('RHDV2', 365),
            VaccineTemplate('Myxomatosis', 180),
          ],
        _ => const [],
      };
}
```

---

## 4. UI Screens & Widgets (Prompts 16–20)

### Prompt 16 — Bottom Navigation Shell
> **Prompt:** Build `HomeShell` with Material 3 `NavigationBar` switching between Dashboard, Reminders, and Passport tabs.

```dart
// lib/screens/home_shell.dart
import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'passport_screen.dart';
import 'reminders_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _screens = [
    DashboardScreen(),
    RemindersScreen(),
    PassportScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.pets_outlined),
            selectedIcon: Icon(Icons.pets),
            label: 'Pets',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            selectedIcon: Icon(Icons.notifications),
            label: 'Reminders',
          ),
          NavigationDestination(
            icon: Icon(Icons.badge_outlined),
            selectedIcon: Icon(Icons.badge),
            label: 'Passport',
          ),
        ],
      ),
    );
  }
}
```

### Prompt 17 — Emergency Allergy Banner Widget
> **Prompt:** Create a high-visibility `AllergyBanner` widget shown on pet cards, profiles, and emergency views whenever severe/anaphylactic allergies exist.

```dart
// lib/widgets/allergy_banner.dart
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
```

### Prompt 18 — Pet Summary Card Widget
> **Prompt:** Build a responsive `PetCard` displaying name, species/breed, age, copyable microchip number, allergy indicator, vaccine compliance chip, and quick Passport export action.

```dart
// lib/widgets/pet_card.dart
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
                    child: Text(pet.name.characters.first.toUpperCase()),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(pet.name,
                            style: Theme.of(context).textTheme.titleMedium),
                        Text('${pet.breed} • ${pet.ageLabel}'),
                      ],
                    ),
                  ),
                  Chip(
                    label: Text(status.name),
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
```

### Prompt 19 — Dashboard Screen & Empty State
> **Prompt:** Build `DashboardScreen` listing all pets with search/add actions and a friendly onboarding empty state when no pets are registered yet.

```dart
// lib/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pet_health_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/pet_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetHealthProvider>();
    final pets = provider.pets;

    return Scaffold(
      appBar: AppBar(title: const Text('Pet Health Records')),
      body: pets.isEmpty
          ? EmptyState(
              icon: Icons.pets,
              title: 'No pets added yet',
              message:
                  'Add your first pet to track vaccines, deworming, allergies, microchip ID, and generate a shareable Passport PDF.',
              actionLabel: 'Add Pet',
              onAction: () => _openAddPetFlow(context),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: pets.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final pet = pets[index];
                return PetCard(
                  pet: pet,
                  status: provider.overallStatus(pet.id),
                  hasCriticalAllergy:
                      provider.criticalAllergiesFor(pet.id).isNotEmpty,
                  onTap: () {}, // Navigate to PetProfileScreen(petId: pet.id)
                  onExportPassport: () {}, // Open Passport export sheet
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddPetFlow(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Pet'),
      ),
    );
  }

  void _openAddPetFlow(BuildContext context) {
    // Open OnboardingScreen or Add Pet bottom sheet
  }
}

// lib/widgets/empty_state.dart
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.add),
              label: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
```

### Prompt 20 — Unified Medical History Timeline Tile
> **Prompt:** Create a filterable chronological timeline tile combining vaccinations, deworming, vet visits, surgeries, and notes with category icons and badges.

```dart
// lib/widgets/timeline_tile.dart
import 'package:flutter/material.dart';
import '../extensions/pet_health_extensions.dart';

class TimelineTile extends StatelessWidget {
  final DateTime date;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final bool hasAttachment;

  const TimelineTile({
    super.key,
    required this.date,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    this.hasAttachment = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: accentColor.withOpacity(0.14),
        child: Icon(icon, color: accentColor),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('${date.shortDate} • $subtitle'),
      trailing: hasAttachment
          ? const Icon(Icons.attach_file, size: 18)
          : null,
    );
  }
}
```

---

## 5. Booster Reminders & Notifications (Prompts 21–24)

### Prompt 21 — Automatic Booster Reminder Engine
> **Prompt:** Build `ReminderEngine` to compute 30-day, 7-day, 1-day, and overdue booster reminders across all pets with deduplication keys.

```dart
// lib/services/reminder_engine.dart
import '../extensions/pet_health_extensions.dart';
import '../models/deworming.dart';
import '../models/pet.dart';
import '../models/vaccination.dart';

enum ReminderKind { vaccination, deworming }

class ReminderItem {
  final String dedupeKey;
  final String petId;
  final String petName;
  final ReminderKind kind;
  final String title;
  final DateTime dueDate;
  final int daysRemaining;

  const ReminderItem({
    required this.dedupeKey,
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
    final items = <ReminderItem>[];

    for (final v in vaccinations) {
      final pet = petMap[v.petId];
      if (pet == null) continue;
      final days = v.nextDueDate.daysFromToday;
      if (days <= windowDays) {
        items.add(ReminderItem(
          dedupeKey: 'vax:${v.id}:${v.nextDueDate.toIso8601String()}',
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
      if (days <= windowDays) {
        items.add(ReminderItem(
          dedupeKey: 'dew:${d.id}:${d.nextDueDate.toIso8601String()}',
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
```

### Prompt 22 — Local Push Notification Scheduler
> **Prompt:** Implement `NotificationService` using `flutter_local_notifications` and `timezone` to schedule booster alerts 30 days, 7 days, and 1 day before due dates.

```dart
// lib/services/notification_service.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);
  }

  Future<void> scheduleBoosterAlerts({
    required int baseId,
    required String petName,
    required String title,
    required DateTime dueDate,
  }) async {
    const offsets = [30, 7, 1];
    for (int i = 0; i < offsets.length; i++) {
      final trigger = dueDate.subtract(Duration(days: offsets[i]));
      if (trigger.isBefore(DateTime.now())) continue;

      await _plugin.zonedSchedule(
        baseId + i,
        '$petName: $title due in ${offsets[i]} day(s)',
        'Tap to view certificate details or reschedule.',
        tz.TZDateTime.from(trigger, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'booster_reminders',
            'Booster Reminders',
            channelDescription: 'Pet vaccination and deworming reminders',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }
}
```

### Prompt 23 — Reminders Screen with Snooze & Complete Actions
> **Prompt:** Build `RemindersScreen` separating Overdue, Due Soon, and Upcoming reminders with one-tap "Mark Done" (logs the next record) and "Snooze 3 days" controls.

```dart
// lib/screens/reminders_screen.dart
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
    final engine = ReminderEngine();
    final pets = provider.pets;
    final items = engine.computeUpcoming(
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
                    trailing: TextButton(
                      onPressed: () {
                        // Prompt owner to log new certificate/dose date
                      },
                      child: const Text('Done'),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
```

### Prompt 24 — `.ics` Calendar Export Helper
> **Prompt:** Export any booster or deworming due date as a standard `.ics` calendar invite string so owners can add reminders to Google/Apple Calendar.

```dart
// lib/services/ics_export_service.dart
import 'package:intl/intl.dart';

class IcsExportService {
  static String buildBoosterEvent({
    required String uid,
    required String petName,
    required String title,
    required DateTime dueDate,
  }) {
    final day = DateFormat('yyyyMMdd').format(dueDate);
    final stamp = DateFormat("yyyyMMdd'T'HHmmss'Z'").format(DateTime.now().toUtc());
    return '''
BEGIN:VCALENDAR
VERSION:2.0
PRODID:-//Pet Health Passport//EN
BEGIN:VEVENT
UID:$uid@pethealthpassport
DTSTAMP:$stamp
DTSTART;VALUE=DATE:$day
SUMMARY:$petName - $title
DESCRIPTION:Automatic reminder from Pet Health Passport.
BEGIN:VALARM
TRIGGER:-P7D
ACTION:DISPLAY
DESCRIPTION:$petName - $title due in 7 days
END:VALARM
END:VEVENT
END:VCALENDAR
'''.trim();
  }
}
```

---

## 6. Shareable Passport PDF, Security & Testing (Prompts 25–30)

### Prompt 25 — Shareable Passport PDF Generator (Boarding / Travel / Emergency)
> **Prompt:** Build `PassportPdfService` generating a print-ready A4 Passport PDF with purpose-specific presets (`boarding`, `travel`, `emergency`), allergy warning banner, microchip QR code, vaccination table, deworming log, medical history, and privacy filter for private vet notes.

```dart
// lib/services/passport_pdf_service.dart
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../extensions/pet_health_extensions.dart';
import '../models/allergy.dart';
import '../models/deworming.dart';
import '../models/medical_record.dart';
import '../models/pet.dart';
import '../models/vaccination.dart';
import '../models/vet_note.dart';

enum PassportMode { boarding, travel, emergency }

class PassportPdfService {
  Future<Uint8List> buildPassport({
    required Pet pet,
    required PassportMode mode,
    required List<VaccinationRecord> vaccinations,
    required List<DewormingRecord> dewormings,
    required List<AllergyRecord> allergies,
    required List<MedicalRecord> history,
    required List<VetNote> vetNotes,
    bool includePrivateNotes = false,
    String? shareUrl,
  }) async {
    final doc = pw.Document();
    final filteredNotes =
        vetNotes.where((n) => includePrivateNotes || !n.isPrivate).toList();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (_) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'PET HEALTH PASSPORT — ${mode.name.toUpperCase()}',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.teal800,
                    ),
                  ),
                  pw.Text('${pet.name} • ${pet.breed} • ${pet.ageLabel}'),
                  pw.Text('Microchip: ${pet.formattedMicrochip}'),
                  pw.Text('Owner: ${pet.ownerName} (${pet.ownerPhone})'),
                  if (pet.primaryVetName != null)
                    pw.Text(
                      'Vet: ${pet.primaryVetName} (${pet.primaryVetPhone ?? ''})',
                    ),
                ],
              ),
              if ((shareUrl ?? pet.microchipNumber ?? '').isNotEmpty)
                pw.BarcodeWidget(
                  barcode: pw.Barcode.qrCode(),
                  data: shareUrl ?? pet.microchipNumber!,
                  width: 72,
                  height: 72,
                ),
            ],
          ),
          pw.SizedBox(height: 14),
          if (allergies.isNotEmpty)
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: PdfColors.red50,
                border: pw.Border.all(color: PdfColors.red700),
              ),
              child: pw.Text(
                'ALLERGIES: ${allergies.map((a) => '${a.allergen} (${a.severity.label}) - ${a.reaction}').join(' | ')}',
                style: pw.TextStyle(
                  color: PdfColors.red900,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
          pw.SizedBox(height: 14),
          pw.Text(
            'Vaccinations',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: ['Vaccine', 'Date Given', 'Next Due', 'Batch', 'Vet'],
            data: vaccinations
                .map((v) => [
                      v.vaccineName,
                      v.dateGiven.shortDate,
                      v.nextDueDate.shortDate,
                      v.batchNumber ?? '-',
                      v.vetName,
                    ])
                .toList(),
          ),
          if (mode != PassportMode.travel && dewormings.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            pw.Text(
              'Deworming History',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headers: ['Product', 'Date', 'Weight (kg)', 'Dose', 'Next Due'],
              data: dewormings
                  .map((d) => [
                        d.productName,
                        d.dateGiven.shortDate,
                        d.weightKgAtDose.toStringAsFixed(1),
                        d.dosage,
                        d.nextDueDate.shortDate,
                      ])
                  .toList(),
            ),
          ],
          if (mode == PassportMode.emergency && history.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            pw.Text(
              'Medical History',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            ...history.map((m) => pw.Bullet(
                  text: '${m.date.shortDate} — ${m.title}: ${m.summary}',
                )),
          ],
          if (filteredNotes.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            pw.Text(
              'Vet Notes',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            ...filteredNotes.map((n) => pw.Bullet(
                  text: '${n.createdAt.shortDate} (${n.author}): ${n.content}',
                )),
          ],
        ],
      ),
    );

    return doc.save();
  }
}
```

### Prompt 26 — Passport Export & Share Screen
> **Prompt:** Create `PassportScreen` letting owners select a pet, choose Boarding / Travel / Emergency mode, toggle private vet notes, preview, print, or share the generated PDF.

```dart
// lib/screens/passport_screen.dart
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../providers/pet_health_provider.dart';
import '../services/passport_pdf_service.dart';

class PassportScreen extends StatefulWidget {
  const PassportScreen({super.key});

  @override
  State<PassportScreen> createState() => _PassportScreenState();
}

class _PassportScreenState extends State<PassportScreen> {
  String? _selectedPetId;
  PassportMode _mode = PassportMode.boarding;
  bool _includePrivateNotes = false;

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
                          label: Text('Boarding')),
                      ButtonSegment(
                          value: PassportMode.travel, label: Text('Travel')),
                      ButtonSegment(
                          value: PassportMode.emergency,
                          label: Text('Emergency')),
                    ],
                    selected: {_mode},
                    onSelectionChanged: (s) => setState(() => _mode = s.first),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Include private vet notes'),
                    value: _includePrivateNotes,
                    onChanged: (v) => setState(() => _includePrivateNotes = v),
                  ),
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
```

### Prompt 27 — Expiring Shareable Link Token Generator
> **Prompt:** Generate cryptographically random, revocable, time-limited share tokens for QR-linked read-only passport URLs.

```dart
// lib/services/share_link_service.dart
import 'dart:convert';
import 'dart:math';

class ShareLink {
  final String token;
  final String petId;
  final DateTime expiresAt;
  final bool revoked;

  const ShareLink({
    required this.token,
    required this.petId,
    required this.expiresAt,
    this.revoked = false,
  });

  bool get isActive => !revoked && DateTime.now().isBefore(expiresAt);
  String buildUrl(String baseUrl) => '$baseUrl/passport/$token';
}

class ShareLinkService {
  ShareLink createLink({
    required String petId,
    Duration ttl = const Duration(days: 7),
  }) {
    final rng = Random.secure();
    final bytes = List<int>.generate(24, (_) => rng.nextInt(256));
    final token = base64UrlEncode(bytes).replaceAll('=', '');
    return ShareLink(
      token: token,
      petId: petId,
      expiresAt: DateTime.now().add(ttl),
    );
  }
}
```

### Prompt 28 — Realistic Demo Seed Data
> **Prompt:** Add realistic demo data (a senior dog with a severe allergy, a puppy due for a booster soon, and an indoor cat) so the app can be previewed immediately.

```dart
// lib/services/seed_data.dart
import '../models/allergy.dart';
import '../models/deworming.dart';
import '../models/pet.dart';
import '../models/vaccination.dart';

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
}
```

### Prompt 29 — Unit Tests for Validation, Extensions & Reminders
> **Prompt:** Write Flutter unit tests covering microchip validation, booster reminder sorting/filtering, and deworming next-due date calculation.

```dart
// test/pet_health_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:pet_health_passport/models/deworming.dart';
import 'package:pet_health_passport/services/microchip_validator.dart';

void main() {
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
}
```

### Prompt 30 — Verification & Release Build Commands
> **Prompt:** Run static analysis, unit tests, and produce release APK and App Bundle artifacts (copied into `Common-Template/apk/` without committing the large binaries).

```powershell
cd Common-Template\Source-Code
flutter analyze
flutter test
flutter build apk --release
flutter build appbundle --release

Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\pet_health_passport-1.0.0.apk
Copy-Item build\app\outputs\bundle\release\app-release.aab ..\apk\pet_health_passport-1.0.0.aab
```

---

## Security Checklist (Apply Before Production)
- Never commit API keys, secrets, or `android/local.properties`.
- Restrict public Passport links with unguessable 24-byte random tokens, TTL expiration, and instant revocation.
- Sanitize filenames and verify MIME type + size before saving/uploading vaccination certificates.
- Default `isPrivate = true` for sensitive owner/vet notes so they are excluded from Boarding and Travel PDFs unless explicitly opted in.
