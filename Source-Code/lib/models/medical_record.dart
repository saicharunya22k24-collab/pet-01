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

  factory MedicalRecord.fromJson(Map<String, dynamic> json) => MedicalRecord(
        id: json['id'] as String,
        petId: json['petId'] as String,
        category: MedicalCategory.values.byName(json['category'] as String),
        title: json['title'] as String,
        date: DateTime.parse(json['date'] as String),
        vetName: json['vetName'] as String?,
        summary: json['summary'] as String,
        attachmentPath: json['attachmentPath'] as String?,
      );
}
