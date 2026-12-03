enum PatientSpecies { dog, cat, horse, other }

extension PatientSpeciesLabel on PatientSpecies {
  String get label => switch (this) {
    PatientSpecies.dog => 'Dog',
    PatientSpecies.cat => 'Cat',
    PatientSpecies.horse => 'Horse',
    PatientSpecies.other => 'Other',
  };
}

PatientSpecies patientSpeciesFromLabel(String label) => switch (label.toLowerCase()) {
  'dog' => PatientSpecies.dog,
  'cat' => PatientSpecies.cat,
  'horse' => PatientSpecies.horse,
  _ => PatientSpecies.other,
};

enum DoctorAppointmentStatus { scheduled, confirmed, checkedIn, inProgress, completed, cancelled, noShow, rescheduled }

extension DoctorAppointmentStatusLabel on DoctorAppointmentStatus {
  String get label => switch (this) {
    DoctorAppointmentStatus.scheduled => 'Scheduled',
    DoctorAppointmentStatus.confirmed => 'Confirmed',
    DoctorAppointmentStatus.checkedIn => 'Checked in',
    DoctorAppointmentStatus.inProgress => 'In progress',
    DoctorAppointmentStatus.completed => 'Completed',
    DoctorAppointmentStatus.cancelled => 'Cancelled',
    DoctorAppointmentStatus.noShow => 'No show',
    DoctorAppointmentStatus.rescheduled => 'Rescheduled',
  };
}

class DoctorPatient {
  DoctorPatient({
    required this.id,
    required this.name,
    required this.species,
    this.breed = '',
    this.gender = '',
    this.dateOfBirth,
    this.weightKg,
    this.color = '',
    this.speciesName,
    this.microchip = '',
    this.allergies = '',
    this.medicalNotes = '',
    this.notes = '',
    required this.ownerName,
    this.ownerPhone = '',
    this.ownerEmail = '',
    this.emergencyContact = '',
    this.emergencyPhone = '',
  });

  final String id;
  String name;
  PatientSpecies species;
  String? speciesName;
  String get speciesLabel => speciesName ?? species.label;
  String breed;
  String gender;
  DateTime? dateOfBirth;
  double? weightKg;
  String color;
  String microchip;
  String allergies;
  String medicalNotes;
  String notes;
  String ownerName;
  String ownerPhone;
  String ownerEmail;
  String emergencyContact;
  String emergencyPhone;

  int get profileCompletion {
    final fields = [
      name.trim().isNotEmpty,
      speciesLabel.trim().isNotEmpty,
      breed.trim().isNotEmpty,
      gender.trim().isNotEmpty,
      dateOfBirth != null,
      weightKg != null && weightKg! > 0,
      color.trim().isNotEmpty,
      microchip.trim().isNotEmpty,
      ownerName.trim().isNotEmpty,
      ownerPhone.trim().isNotEmpty,
    ];
    return (fields.where((value) => value).length * 100 / fields.length).round();
  }

  String get ageLabel {
    final dob = dateOfBirth;
    if (dob == null) return 'Age not added';
    final months = (DateTime.now().year - dob.year) * 12 + DateTime.now().month - dob.month;
    if (months < 12) return '${months < 0 ? 0 : months} months';
    var years = DateTime.now().year - dob.year;
    if (DateTime.now().month < dob.month ||
        (DateTime.now().month == dob.month && DateTime.now().day < dob.day)) years--;
    return '${years < 0 ? 0 : years} years';
  }
}

class DoctorAppointment {
  DoctorAppointment({
    required this.id,
    required this.patientId,
    required this.title,
    required this.dateTime,
    this.durationMinutes = 30,
    this.reason = '',
    this.notes = '',
    this.status = DoctorAppointmentStatus.scheduled,
    this.statusName,
    this.reminderEnabled = true,
    this.reminderLeadMinutes = 30,
    this.reminderCustomAt,
  });

  final String id;
  String patientId;
  String title;
  DateTime dateTime;
  int durationMinutes;
  DateTime get endDateTime => dateTime.add(Duration(minutes: durationMinutes));
  String reason;
  String notes;
  DoctorAppointmentStatus status;
  String? statusName;
  bool reminderEnabled;
  int reminderLeadMinutes;
  DateTime? reminderCustomAt;
}
