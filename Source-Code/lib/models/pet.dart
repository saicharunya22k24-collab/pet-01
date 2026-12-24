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

  Pet copyWith({
    String? name,
    PetSpecies? species,
    String? breed,
    DateTime? dateOfBirth,
    double? weightKg,
    String? photoPath,
    String? microchipNumber,
    String? microchipRegistry,
    String? ownerName,
    String? ownerPhone,
    String? primaryVetName,
    String? primaryVetPhone,
    bool? isDeleted,
  }) =>
      Pet(
        id: id,
        name: name ?? this.name,
        species: species ?? this.species,
        breed: breed ?? this.breed,
        dateOfBirth: dateOfBirth ?? this.dateOfBirth,
        weightKg: weightKg ?? this.weightKg,
        photoPath: photoPath ?? this.photoPath,
        microchipNumber: microchipNumber ?? this.microchipNumber,
        microchipRegistry: microchipRegistry ?? this.microchipRegistry,
        ownerName: ownerName ?? this.ownerName,
        ownerPhone: ownerPhone ?? this.ownerPhone,
        primaryVetName: primaryVetName ?? this.primaryVetName,
        primaryVetPhone: primaryVetPhone ?? this.primaryVetPhone,
        isDeleted: isDeleted ?? this.isDeleted,
      );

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
