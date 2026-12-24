class DewormingRecord {
  final String id;
  final String petId;
  final String productName;
  final String? activeIngredient;
  final DateTime dateGiven;
  final double weightKgAtDose;
  final String dosage;
  final int frequencyDays;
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

  DewormingRecord copyWith({
    DateTime? dateGiven,
    double? weightKgAtDose,
    String? dosage,
    int? frequencyDays,
    DateTime? nextDueDate,
  }) =>
      DewormingRecord(
        id: id,
        petId: petId,
        productName: productName,
        activeIngredient: activeIngredient,
        dateGiven: dateGiven ?? this.dateGiven,
        weightKgAtDose: weightKgAtDose ?? this.weightKgAtDose,
        dosage: dosage ?? this.dosage,
        frequencyDays: frequencyDays ?? this.frequencyDays,
        nextDueDate: nextDueDate ?? this.nextDueDate,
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
