enum PetSpecies { dog, cat, horse }

extension PetSpeciesLabel on PetSpecies {
  String get label => switch (this) {
    PetSpecies.dog => 'Dog',
    PetSpecies.cat => 'Cat',
    PetSpecies.horse => 'Horse',
  };
  String get asset => switch (this) {
    PetSpecies.dog => 'assets/images/pets/dog.svg',
    PetSpecies.cat => 'assets/images/pets/cat.svg',
    PetSpecies.horse => 'assets/images/pets/horse.svg',
  };
}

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
  });

  final String id;
  String name;
  PetSpecies species;
  String breed;
  String gender;
  DateTime? dateOfBirth;
  double? weightKg;
  String color;
  String microchip;
  String notes;
  String? imagePath;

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
