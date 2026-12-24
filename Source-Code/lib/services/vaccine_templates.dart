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
