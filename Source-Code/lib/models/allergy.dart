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

  Map<String, dynamic> toJson() => {
        'id': id,
        'petId': petId,
        'allergen': allergen,
        'severity': severity.name,
        'reaction': reaction,
        'emergencyAction': emergencyAction,
      };

  factory AllergyRecord.fromJson(Map<String, dynamic> json) => AllergyRecord(
        id: json['id'] as String,
        petId: json['petId'] as String,
        allergen: json['allergen'] as String,
        severity: AllergySeverity.values.byName(json['severity'] as String),
        reaction: json['reaction'] as String,
        emergencyAction: json['emergencyAction'] as String?,
      );
}
