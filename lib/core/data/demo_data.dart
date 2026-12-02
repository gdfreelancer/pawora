import '../../features/owner/pets/data/pet_store.dart';
import '../../features/owner/pets/domain/pet.dart';
import '../../features/owner/health/data/health_store.dart';
import '../../features/owner/health/domain/health_models.dart';
import '../../features/owner/daily_care/data/daily_care_store.dart';
import '../../features/owner/daily_care/domain/daily_care_models.dart';
import '../../features/owner/additional/data/owner_additional_store.dart';
import '../../features/owner/additional/domain/owner_additional_models.dart';
import '../../features/doctor/data/doctor_store.dart';
import '../../features/doctor/domain/doctor_models.dart';
import '../../features/doctor/domain/clinical_models.dart';
import '../../features/doctor/domain/practice_models.dart';
import '../../features/doctor/domain/doctor_reminder.dart';

/// Temporary in-memory sample data for exploring both Pawora roles.
///
/// The seed runs once per app process and uses the same stores as the UI, so
/// normal add/edit/delete actions operate on these records. Replace this
/// source with a repository/database implementation when persistence is added.
class DemoData {
  DemoData._();

  static bool _seeded = false;

  static void seed() {
    if (_seeded) return;
    _seeded = true;
    _seedOwnerData();
    _seedDoctorData();
  }

  static void _seedOwnerData() {
    final pets = PetStore.instance;
    final health = HealthStore.instance;
    final dailyCare = DailyCareStore.instance;
    final additional = OwnerAdditionalStore.instance;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    const buddyId = 'demo-owner-buddy';
    const lunaId = 'demo-owner-luna';

    pets.add(Pet(
      id: buddyId, name: 'Buddy', species: PetSpecies.dog,
      breed: 'Golden Retriever', gender: 'Male',
      dateOfBirth: DateTime(now.year - 3, 4, 12),
      weightKg: 28.4, color: 'Golden',
      notes: 'Friendly and energetic. Enjoys long walks.',
    ));
    pets.add(Pet(
      id: lunaId, name: 'Luna', species: PetSpecies.cat,
      breed: 'Persian', gender: 'Female',
      dateOfBirth: DateTime(now.year - 2, 9, 5),
      weightKg: 4.6, color: 'White',
      notes: 'Calm indoor cat. Prefers wet food.',
    ));

    health.addAppointment(Appointment(
      id: 'demo-owner-appointment-1', petId: buddyId,
      type: 'Routine check-up',
      dateTime: today.add(const Duration(days: 2, hours: 10)),
      reason: 'Annual wellness examination',
      clinic: 'Happy Paws Veterinary Clinic', vetName: 'Dr. A. Mehta',
      fee: 800, notes: 'Bring previous vaccination card.', reminderEnabled: false,
    ));
    health.addAppointment(Appointment(
      id: 'demo-owner-appointment-2', petId: lunaId,
      type: 'Dental check',
      dateTime: today.add(const Duration(days: 6, hours: 15)),
      reason: 'Routine dental examination',
      clinic: 'Happy Paws Veterinary Clinic', vetName: 'Dr. A. Mehta',
      fee: 600, reminderEnabled: false,
    ));
    health.addTreatment(Treatment(
      id: 'demo-owner-treatment-1', petId: buddyId,
      name: 'Joint care supplement', dosage: '1 tablet',
      frequency: 'Once daily',
      startDate: today.subtract(const Duration(days: 3)),
      endDate: today.add(const Duration(days: 11)),
      instructions: 'Give with food as advised by the veterinarian.',
      diagnosis: 'Joint support', notes: 'Temporary demo treatment record.', reminderEnabled: false,
      takenDays: {today.subtract(const Duration(days: 1)).toIso8601String().substring(0, 10)},
    ));
    health.addTreatment(Treatment(
      id: 'demo-owner-treatment-2', petId: lunaId,
      name: 'Deworming medicine', dosage: 'As prescribed',
      frequency: 'Single dose', startDate: today, endDate: today,
      instructions: 'Follow the veterinarian prescription.',
      diagnosis: 'Routine deworming', status: CareStatus.completed, reminderEnabled: false,
    ));
    health.addWeight(WeightEntry(
      id: 'demo-owner-weight-1', petId: buddyId, kg: 28.4,
      date: today.subtract(const Duration(days: 2)),
      note: 'Healthy body condition.',
    ));
    health.addWeight(WeightEntry(
      id: 'demo-owner-weight-2', petId: lunaId, kg: 4.6,
      date: today.subtract(const Duration(days: 1)),
      note: 'Routine weight check.',
    ));
    health.addVital(VitalEntry(
      id: 'demo-owner-vital-1', petId: buddyId,
      date: today.subtract(const Duration(days: 2)),
      temperatureC: 38.5, heartRate: 92, respiratoryRate: 22,
      appetite: 'Normal', waterIntake: 'Normal', stool: 'Normal',
      sleepHours: 10, notes: 'Routine home observation.',
    ));
    health.addVaccination(Vaccination(
      id: 'demo-owner-vaccine-1', petId: buddyId,
      name: 'Annual booster',
      administeredOn: today.subtract(const Duration(days: 40)),
      nextDue: today.add(const Duration(days: 325)),
      dose: '1 dose', veterinarian: 'Dr. A. Mehta',
    ));
    health.addRecord(MedicalRecord(
      id: 'demo-owner-record-1', petId: buddyId,
      type: 'Consultation', title: 'Annual wellness check',
      date: today.subtract(const Duration(days: 2)),
      diagnosis: 'No concern noted', symptoms: 'No symptoms reported',
      treatment: 'Routine examination', veterinarian: 'Dr. A. Mehta',
      notes: 'Sample medical history entry.',
    ));
    health.addRecord(MedicalRecord(
      id: 'demo-owner-record-2', petId: lunaId,
      type: 'Dental', title: 'Dental examination',
      date: today.subtract(const Duration(days: 12)),
      diagnosis: 'Mild tartar build-up',
      treatment: 'Dental care guidance provided',
      veterinarian: 'Dr. A. Mehta',
    ));

    dailyCare.addMeal(MealEntry(
      id: 'demo-owner-meal-1', petId: buddyId,
      food: 'Adult dry food', amount: '180', unit: 'g',
      mealType: 'Breakfast', dateTime: today.add(const Duration(hours: 8)),
      brand: 'Sample Pet Nutrition',
    ));
    dailyCare.addMeal(MealEntry(
      id: 'demo-owner-meal-2', petId: lunaId,
      food: 'Chicken wet food', amount: '1', unit: 'pouch',
      mealType: 'Dinner', dateTime: today.add(const Duration(hours: 19)),
      brand: 'Sample Pet Nutrition',
    ));
    dailyCare.addActivity(ActivityEntry(
      id: 'demo-owner-activity-1', petId: buddyId,
      activity: 'Walk', durationMinutes: 30,
      dateTime: today.subtract(const Duration(hours: 2)),
      distanceKm: 2.1, intensity: 'Moderate',
      notes: 'Morning neighbourhood walk.',
    ));
    dailyCare.addGrooming(GroomingEntry(
      id: 'demo-owner-grooming-1', petId: lunaId,
      service: 'Brushing', date: today.subtract(const Duration(days: 3)),
      provider: 'Home care', nextDue: today.add(const Duration(days: 4)),
      notes: 'Coat brushed gently.',
    ));

    additional.addReminder(CareReminder(
      id: 'demo-owner-reminder-1', petId: buddyId,
      title: 'Evening walk', category: 'Exercise',
      dueAt: today.add(const Duration(hours: 18)), repeat: 'Daily',
    ));
    additional.addReminder(CareReminder(
      id: 'demo-owner-reminder-2', petId: lunaId,
      title: 'Grooming check', category: 'Grooming',
      dueAt: today.add(const Duration(days: 2)),
    ));
    additional.saveTraining(TrainingProgress(
      id: 'demo-owner-training-1', petId: buddyId,
      topic: 'Basic obedience', completedSteps: 3,
      notes: 'Practising sit, stay and recall.',
    ));
    additional.addContact(EmergencyContact(
      id: 'demo-owner-emergency-1', name: 'Aarav Mehta',
      phone: '+91 98765 43210', type: 'Veterinarian',
      address: 'Happy Paws Veterinary Clinic',
      notes: 'Call for urgent pet-care guidance.',
    ));
  }

  static void _seedDoctorData() {
    final store = DoctorStore.instance;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    const maxId = 'demo-doctor-max';
    const bellaId = 'demo-doctor-bella';

    store.addPatient(DoctorPatient(
      id: maxId, name: 'Max', species: PatientSpecies.dog,
      breed: 'Labrador Retriever', gender: 'Male',
      dateOfBirth: DateTime(now.year - 4, 2, 18),
      weightKg: 31.2, color: 'Black', ownerName: 'Rohan Shah',
      ownerPhone: '+91 98765 11111', ownerEmail: 'rohan@example.com',
      allergies: 'None reported', medicalNotes: 'Active, friendly patient.',
      emergencyContact: 'Neha Shah', emergencyPhone: '+91 98765 22222',
    ));
    store.addPatient(DoctorPatient(
      id: bellaId, name: 'Bella', species: PatientSpecies.cat,
      breed: 'Persian', gender: 'Female',
      dateOfBirth: DateTime(now.year - 2, 7, 9),
      weightKg: 4.2, color: 'Cream', ownerName: 'Priya Patel',
      ownerPhone: '+91 98765 33333', ownerEmail: 'priya@example.com',
      allergies: 'No known allergies',
    ));

    store.addAppointment(DoctorAppointment(
      id: 'demo-doctor-appointment-1', patientId: maxId,
      title: 'General health check',
      dateTime: today.add(const Duration(days: 1, hours: 10)),
      durationMinutes: 30, reason: 'Routine wellness examination', reminderEnabled: false,
      notes: 'Demo appointment.',
    ));
    store.addAppointment(DoctorAppointment(
      id: 'demo-doctor-appointment-2', patientId: bellaId,
      title: 'Vaccination visit',
      dateTime: today.add(const Duration(days: 3, hours: 12)),
      durationMinutes: 20, reason: 'Annual vaccination', reminderEnabled: false,
    ));

    store.addClinicalEntry(DoctorClinicalEntry(
      id: 'demo-doctor-treatment-1', patientId: maxId,
      kind: ClinicalEntryKind.treatment, title: 'Skin irritation care plan',
      date: today.subtract(const Duration(days: 2)),
      diagnosis: 'Mild skin irritation',
      medicine: 'Vet-approved topical care', dosage: 'As directed',
      frequency: 'Twice daily', duration: '7 days',
      instructions: 'Apply only to the affected area.',
      sideEffects: 'Stop and reassess if irritation worsens.',
      followUpDate: today.add(const Duration(days: 5)), reminderEnabled: false,
    ));
    store.addClinicalEntry(DoctorClinicalEntry(
      id: 'demo-doctor-record-1', patientId: bellaId,
      kind: ClinicalEntryKind.medicalRecord, title: 'Routine consultation',
      date: today.subtract(const Duration(days: 5)),
      diagnosis: 'Healthy on examination',
      symptoms: 'No concerns reported',
      findings: 'Normal general examination.',
      plan: 'Continue routine preventive care.',
    ));
    store.addClinicalEntry(DoctorClinicalEntry(
      id: 'demo-doctor-note-1', patientId: maxId,
      kind: ClinicalEntryKind.clinicalNote, title: 'Follow-up observation',
      date: today.subtract(const Duration(days: 1)),
      symptoms: 'Occasional scratching',
      findings: 'Small area of skin redness.',
      plan: 'Monitor response to care plan.',
      followUpDate: today.add(const Duration(days: 5)),
    ));
    store.addClinicalEntry(DoctorClinicalEntry(
      id: 'demo-doctor-prescription-1', patientId: bellaId,
      kind: ClinicalEntryKind.prescription,
      title: 'Sample wellness prescription',
      date: today.subtract(const Duration(days: 4)),
      diagnosis: 'Routine preventive care',
      medicine: 'Veterinarian-prescribed product',
      dosage: 'As prescribed', frequency: 'As directed',
      duration: 'As directed',
      instructions: 'Use only according to the veterinary advice.',
      prescriber: 'Dr. Ananya Mehta', refills: '0',
    ));

    store.addPracticeRecord(DoctorPracticeRecord(
      id: 'demo-doctor-vital-1', patientId: maxId,
      kind: PracticeRecordKind.vital, title: 'Weight measurement',
      date: today.subtract(const Duration(days: 1)),
      detail: '31.2 kg', result: 'Recorded during routine visit',
    ));
    store.addPracticeRecord(DoctorPracticeRecord(
      id: 'demo-doctor-vaccine-1', patientId: bellaId,
      kind: PracticeRecordKind.vaccination, title: 'Annual vaccine',
      date: today.subtract(const Duration(days: 20)),
      detail: 'Dose recorded', result: 'Next due in one year',
      status: 'Completed', dueDate: today.add(const Duration(days: 345)),
    ));
    store.addPracticeRecord(DoctorPracticeRecord(
      id: 'demo-doctor-lab-1', patientId: maxId,
      kind: PracticeRecordKind.laboratory, title: 'Routine blood panel',
      date: today.subtract(const Duration(days: 7)),
      detail: 'Sample result for UI demonstration',
      result: 'Within entered reference range',
    ));
    store.addPracticeRecord(DoctorPracticeRecord(
      id: 'demo-doctor-invoice-1', patientId: bellaId,
      kind: PracticeRecordKind.invoice, title: 'Consultation fee',
      date: today.subtract(const Duration(days: 4)),
      detail: 'Consultation', amount: 600, status: 'Unpaid',
      dueDate: today.add(const Duration(days: 3)),
    ));

    store.addReminder(DoctorReminder(
      id: 'demo-doctor-reminder-1', title: 'Max follow-up',
      dueAt: today.add(const Duration(days: 5, hours: 11)),
      category: DoctorReminderCategory.followUp, patientId: maxId,
      notes: 'Review skin condition.',
    ));
    store.addReminder(DoctorReminder(
      id: 'demo-doctor-reminder-2', title: 'Review outstanding invoice',
      dueAt: today.add(const Duration(days: 2)),
      category: DoctorReminderCategory.payment, patientId: bellaId,
    ));

    store.updatePracticeProfile(DoctorPracticeProfile(
      doctorName: 'Dr. Ananya Mehta',
      clinicName: 'Happy Paws Veterinary Clinic',
      phone: '+91 98765 44444',
      email: 'hello@happypaws.example',
      address: 'Ahmedabad, Gujarat',
      hours: 'Mon–Sat, 9:00 AM–6:00 PM',
      services: 'General consultation, vaccination, preventive care',
      fees: 'Consultation from ₹600',
    ));
  }
}
