enum ClinicalEntryKind { treatment, medicalRecord, clinicalNote, prescription }

extension ClinicalEntryKindLabel on ClinicalEntryKind {
  String get label => switch (this) {
    ClinicalEntryKind.treatment => 'Treatments',
    ClinicalEntryKind.medicalRecord => 'Medical records',
    ClinicalEntryKind.clinicalNote => 'Clinical notes',
    ClinicalEntryKind.prescription => 'Prescriptions',
  };
  String get singular => switch (this) {
    ClinicalEntryKind.treatment => 'Treatment plan',
    ClinicalEntryKind.medicalRecord => 'Medical record',
    ClinicalEntryKind.clinicalNote => 'Clinical note',
    ClinicalEntryKind.prescription => 'Prescription',
  };
}

class DoctorClinicalEntry {
  DoctorClinicalEntry({
    required this.id,
    required this.patientId,
    required this.kind,
    required this.title,
    required this.date,
    DateTime? endDateTime,
    this.diagnosis = '',
    this.symptoms = '',
    this.medicine = '',
    this.dosage = '',
    this.frequency = '',
    this.duration = '',
    this.instructions = '',
    this.sideEffects = '',
    this.milestones = '',
    this.followUpDate,
    this.findings = '',
    this.plan = '',
    this.attachmentReference = '',
    this.prescriber = '',
    this.refills = '',
    this.status = 'Active',
    this.notes = '',
    this.reminderEnabled = true,
    this.reminderLeadMinutes = 30,
    this.reminderCustomAt,
  }) : endDateTime = endDateTime ?? date.add(const Duration(minutes: 30));

  final String id;
  String patientId;
  ClinicalEntryKind kind;
  String title;
  DateTime date;
  DateTime endDateTime;
  String diagnosis;
  String symptoms;
  String medicine;
  String dosage;
  String frequency;
  String duration;
  String instructions;
  String sideEffects;
  String milestones;
  DateTime? followUpDate;
  String findings;
  String plan;
  String attachmentReference;
  String prescriber;
  String refills;
  String status;
  String notes;
  bool reminderEnabled;
  int reminderLeadMinutes;
  DateTime? reminderCustomAt;

  DoctorClinicalEntry copyWith({
    String? id,
    String? patientId,
    ClinicalEntryKind? kind,
    String? title,
    DateTime? date,
    DateTime? endDateTime,
    String? diagnosis,
    String? symptoms,
    String? medicine,
    String? dosage,
    String? frequency,
    String? duration,
    String? instructions,
    String? sideEffects,
    String? milestones,
    DateTime? followUpDate,
    String? findings,
    String? plan,
    String? attachmentReference,
    String? prescriber,
    String? refills,
    String? status,
    String? notes,
    bool? reminderEnabled,
    int? reminderLeadMinutes,
    DateTime? reminderCustomAt,
  }) => DoctorClinicalEntry(
    id: id ?? this.id,
    patientId: patientId ?? this.patientId,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    date: date ?? this.date,
    endDateTime: endDateTime ?? this.endDateTime,
    diagnosis: diagnosis ?? this.diagnosis,
    symptoms: symptoms ?? this.symptoms,
    medicine: medicine ?? this.medicine,
    dosage: dosage ?? this.dosage,
    frequency: frequency ?? this.frequency,
    duration: duration ?? this.duration,
    instructions: instructions ?? this.instructions,
    sideEffects: sideEffects ?? this.sideEffects,
    milestones: milestones ?? this.milestones,
    followUpDate: followUpDate ?? this.followUpDate,
    findings: findings ?? this.findings,
    plan: plan ?? this.plan,
    attachmentReference: attachmentReference ?? this.attachmentReference,
    prescriber: prescriber ?? this.prescriber,
    refills: refills ?? this.refills,
    status: status ?? this.status,
    notes: notes ?? this.notes,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderLeadMinutes: reminderLeadMinutes ?? this.reminderLeadMinutes,
    reminderCustomAt: reminderCustomAt ?? this.reminderCustomAt,
  );
}

class DoctorPrescriptionTemplate {
  DoctorPrescriptionTemplate({
    required this.id,
    required this.name,
    required this.diagnosis,
    required this.medicine,
    required this.dosage,
    required this.frequency,
    required this.duration,
    required this.instructions,
    required this.prescriber,
    required this.refills,
  });

  final String id;
  String name;
  String diagnosis;
  String medicine;
  String dosage;
  String frequency;
  String duration;
  String instructions;
  String prescriber;
  String refills;

  factory DoctorPrescriptionTemplate.fromEntry(DoctorClinicalEntry entry) =>
    DoctorPrescriptionTemplate(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: entry.title,
      diagnosis: entry.diagnosis,
      medicine: entry.medicine,
      dosage: entry.dosage,
      frequency: entry.frequency,
      duration: entry.duration,
      instructions: entry.instructions,
      prescriber: entry.prescriber,
      refills: entry.refills,
    );
}
