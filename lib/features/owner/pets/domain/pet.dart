enum PetSpecies { dog, cat, horse, other }
enum PetLifecycleStatus { active, deceased, rehomed, archived }
extension PetLifecycleStatusLabel on PetLifecycleStatus {
  String get label => switch (this) { PetLifecycleStatus.active => 'Active', PetLifecycleStatus.deceased => 'Deceased', PetLifecycleStatus.rehomed => 'Rehomed', PetLifecycleStatus.archived => 'Archived' };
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
  String? imagePath;\n  String allergies;\n  String chronicConditions;\n  PetLifecycleStatus status;\n  int get profileCompleteness {\n    final checks = [name.isNotEmpty, breed.isNotEmpty, dateOfBirth != null, weightKg != null, color.isNotEmpty, microchip.isNotEmpty, allergies.isNotEmpty || chronicConditions.isNotEmpty];\n    return (checks.where((value) => value).length * 100 / checks.length).round();\n  }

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
    final months = (DateTime.now().year - dob.year) * 12 + DateTime.now().month - dob.month;
    if (months < 12) return '${months < 0 ? 0 : months} months old';
    return '${ageInYears ?? 0} years old';
  }
}
