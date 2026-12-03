enum PetSpecies { dog, cat, horse, other }
enum PetLifecycleStatus { active, deceased, rehomed, archived }

extension PetLifecycleStatusLabel on PetLifecycleStatus {
  String get label => switch (this) {
    PetLifecycleStatus.active => 'Active',
    PetLifecycleStatus.deceased => 'Deceased',
    PetLifecycleStatus.rehomed => 'Rehomed',
    PetLifecycleStatus.archived => 'Archived',
  };
}

extension PetSpeciesLabel on PetSpecies {
  String get label => switch (this) {
    PetSpecies.dog => 'Dog',
    PetSpecies.cat => 'Cat',
    PetSpecies.horse => 'Horse',
    PetSpecies.other => 'Other',
  };
  String get asset => switch (this) {
    PetSpecies.dog => 'assets/images/pets/dog.svg',
    PetSpecies.cat => 'assets/images/pets/cat.svg',
    PetSpecies.horse => 'assets/images/pets/horse.svg',
    PetSpecies.other => 'assets/images/pets/dog.svg',
  };
}

PetSpecies petSpeciesFromLabel(String label) => switch (label.toLowerCase()) {
  'dog' => PetSpecies.dog,
  'cat' => PetSpecies.cat,
  'horse' => PetSpecies.horse,
  _ => PetSpecies.other,
};

class Pet {
  Pet({
    required this.id,
    required this.name,
    required this.species,
    required this.breed,
    required this.gender,
    required this.dateOfBirth,
    this.weightKg,
    this.color = '',
    this.microchip = '',
    this.notes = '',
    this.imagePath,
    this.speciesName,
    this.allergies = '',
    this.chronicConditions = '',
    this.status = PetLifecycleStatus.active,
  });

  final String id;
  String name;
  PetSpecies species;
  String? speciesName;
  String get speciesLabel => speciesName ?? species.label;
  String breed;
  String gender;
  DateTime? dateOfBirth;
  double? weightKg;
  String color;
  String microchip;
  String notes;
  String? imagePath;
  String allergies;
  String chronicConditions;
  PetLifecycleStatus status;

  int get profileCompleteness {
    final checks = [
      name.trim().isNotEmpty,
      breed.trim().isNotEmpty,
      dateOfBirth != null,
      weightKg != null,
      color.trim().isNotEmpty,
      microchip.trim().isNotEmpty,
      allergies.trim().isNotEmpty || chronicConditions.trim().isNotEmpty,
    ];
    return (checks.where((value) => value).length * 100 / checks.length).round();
  }

  int? get ageInYears {
    final dob = dateOfBirth;
    if (dob == null) return null;
    final now = DateTime.now();
    var years = now.year - dob.year;
    if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) years--;
    return years < 0 ? 0 : years;
  }

  String get ageLabel {
    final dob = dateOfBirth;
    if (dob == null) return 'Age not added';
    final now = DateTime.now();
    var months = (now.year - dob.year) * 12 + now.month - dob.month;
    if (now.day < dob.day) months--;
    if (months < 0) months = 0;
    final years = months ~/ 12;
    final remainingMonths = months % 12;
    if (years == 0) return '$remainingMonths months old';
    if (remainingMonths == 0) return '$years ${years == 1 ? 'year' : 'years'} old';
    return '$years ${years == 1 ? 'year' : 'years'} $remainingMonths ${remainingMonths == 1 ? 'month' : 'months'} old';
  }
}
