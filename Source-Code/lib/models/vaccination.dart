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

  VaccinationRecord copyWith({
    DateTime? dateGiven,
    DateTime? nextDueDate,
    String? batchNumber,
    String? vetName,
    String? vetLicense,
    String? clinicName,
    String? certificatePath,
    String? notes,
  }) =>
      VaccinationRecord(
        id: id,
        petId: petId,
        vaccineName: vaccineName,
        dateGiven: dateGiven ?? this.dateGiven,
        nextDueDate: nextDueDate ?? this.nextDueDate,
        batchNumber: batchNumber ?? this.batchNumber,
        vetName: vetName ?? this.vetName,
        vetLicense: vetLicense ?? this.vetLicense,
        clinicName: clinicName ?? this.clinicName,
        certificatePath: certificatePath ?? this.certificatePath,
        notes: notes ?? this.notes,
      );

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
