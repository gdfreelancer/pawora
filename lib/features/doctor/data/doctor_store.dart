import 'package:flutter/foundation.dart';
import '../domain/doctor_models.dart';
import '../domain/clinical_models.dart';
import '../domain/practice_models.dart';
import '../domain/doctor_reminder.dart';

class DoctorStore extends ChangeNotifier {
  DoctorStore._();
  static final DoctorStore instance = DoctorStore._();

  final List<DoctorPatient> _patients = [];
  final List<DoctorAppointment> _appointments = [];
  final List<DoctorClinicalEntry> _clinicalEntries = [];
  final List<DoctorPrescriptionTemplate> _prescriptionTemplates = [];
  final List<DoctorPracticeRecord> _practiceRecords = [];
  final DoctorPracticeProfile practiceProfile = DoctorPracticeProfile();
  final List<DoctorReminder> _reminders = [];

  List<DoctorPatient> get patients => List.unmodifiable(_patients);
  List<DoctorAppointment> get appointments => List.unmodifiable(_appointments);
  List<DoctorClinicalEntry> get clinicalEntries => List.unmodifiable(_clinicalEntries);
  List<DoctorPrescriptionTemplate> get prescriptionTemplates => List.unmodifiable(_prescriptionTemplates);
  List<DoctorPracticeRecord> get practiceRecords => List.unmodifiable(_practiceRecords);
  List<DoctorReminder> get reminders => List.unmodifiable(_reminders);

  DoctorPatient? patientById(String id) {
    for (final patient in _patients) {
      if (patient.id == id) return patient;
    }
    return null;
  }

  void addPatient(DoctorPatient patient) {
    _patients.add(patient);
    notifyListeners();
  }

  void updatePatient(DoctorPatient patient) {
    final index = _patients.indexWhere((item) => item.id == patient.id);
    if (index < 0) return;
    _patients[index] = patient;
    notifyListeners();
  }

  void removePatient(String id) {
    _patients.removeWhere((item) => item.id == id);
    _appointments.removeWhere((item) => item.patientId == id);
    _clinicalEntries.removeWhere((item) => item.patientId == id);
    _practiceRecords.removeWhere((item) => item.patientId == id);
    _reminders.removeWhere((item) => item.patientId == id);
    notifyListeners();
  }

  void addAppointment(DoctorAppointment appointment) {
    _appointments.add(appointment);
    notifyListeners();
  }

  void updateAppointment(DoctorAppointment appointment) {
    final index = _appointments.indexWhere((item) => item.id == appointment.id);
    if (index < 0) return;
    _appointments[index] = appointment;
    notifyListeners();
  }

  void removeAppointment(String id) {
    _appointments.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void addClinicalEntry(DoctorClinicalEntry entry) {
    _clinicalEntries.add(entry);
    notifyListeners();
  }

  void updateClinicalEntry(DoctorClinicalEntry entry) {
    final index = _clinicalEntries.indexWhere((item) => item.id == entry.id);
    if (index < 0) return;
    _clinicalEntries[index] = entry;
    notifyListeners();
  }

  void removeClinicalEntry(String id) {
    _clinicalEntries.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void addReminder(DoctorReminder reminder) { _reminders.add(reminder); notifyListeners(); }
  void updateReminder(DoctorReminder reminder) {
    final index = _reminders.indexWhere((item) => item.id == reminder.id);
    if (index >= 0) { _reminders[index] = reminder; notifyListeners(); }
  }
  void removeReminder(String id) { _reminders.removeWhere((item) => item.id == id); notifyListeners(); }

  void addPracticeRecord(DoctorPracticeRecord record) { _practiceRecords.add(record); notifyListeners(); }
  void updatePracticeRecord(DoctorPracticeRecord record) {
    final index = _practiceRecords.indexWhere((item) => item.id == record.id);
    if (index >= 0) { _practiceRecords[index] = record; notifyListeners(); }
  }
  void removePracticeRecord(String id) { _practiceRecords.removeWhere((item) => item.id == id); notifyListeners(); }
  void updatePracticeProfile(DoctorPracticeProfile value) {
    practiceProfile.doctorName=value.doctorName; practiceProfile.clinicName=value.clinicName;
    practiceProfile.phone=value.phone; practiceProfile.email=value.email; practiceProfile.address=value.address;
    practiceProfile.hours=value.hours; practiceProfile.services=value.services; practiceProfile.fees=value.fees;
    notifyListeners();
  }

  void savePrescriptionTemplate(DoctorClinicalEntry entry) {
    if (entry.kind != ClinicalEntryKind.prescription) return;
    _prescriptionTemplates.add(DoctorPrescriptionTemplate.fromEntry(entry));
    notifyListeners();
  }

  void updatePrescriptionTemplate(DoctorPrescriptionTemplate value) {
    final index = _prescriptionTemplates.indexWhere((item) => item.id == value.id);
    if (index < 0) return;
    _prescriptionTemplates[index] = value;
    notifyListeners();
  }

  void removePrescriptionTemplate(String id) {
    _prescriptionTemplates.removeWhere((item) => item.id == id);
    notifyListeners();
  }
}
