import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../core/notifications/reminder_notification_service.dart';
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
    for (final item in _appointments.where((item) => item.patientId == id)) { unawaited(ReminderNotificationService.instance.cancel('doctor-appointment-${item.id}')); }
    for (final item in _clinicalEntries.where((item) => item.patientId == id && item.kind == ClinicalEntryKind.treatment)) { unawaited(ReminderNotificationService.instance.cancel('doctor-treatment-${item.id}')); }
    _appointments.removeWhere((item) => item.patientId == id);
    _clinicalEntries.removeWhere((item) => item.patientId == id);
    for (final item in _practiceRecords.where((item) => item.patientId == id)) { unawaited(ReminderNotificationService.instance.cancel('doctor-practice-${item.id}')); }
    for (final item in _reminders.where((item) => item.patientId == id)) { unawaited(ReminderNotificationService.instance.cancel('doctor-task-${item.id}')); }
    _practiceRecords.removeWhere((item) => item.patientId == id);
    _reminders.removeWhere((item) => item.patientId == id);
    notifyListeners();
  }

  void addAppointment(DoctorAppointment appointment) {
    _appointments.add(appointment);
    _syncAppointmentReminder(appointment);
    notifyListeners();
  }

  void updateAppointment(DoctorAppointment appointment) {
    final index = _appointments.indexWhere((item) => item.id == appointment.id);
    if (index < 0) return;
    _appointments[index] = appointment;
    _syncAppointmentReminder(appointment);
    notifyListeners();
  }

  void removeAppointment(String id) {
    _appointments.removeWhere((item) => item.id == id);
    unawaited(ReminderNotificationService.instance.cancel('doctor-appointment-$id'));
    notifyListeners();
  }

  void addClinicalEntry(DoctorClinicalEntry entry) {
    _clinicalEntries.add(entry);
    if (entry.kind == ClinicalEntryKind.treatment) _syncTreatmentReminder(entry);
    notifyListeners();
  }

  void updateClinicalEntry(DoctorClinicalEntry entry) {
    final index = _clinicalEntries.indexWhere((item) => item.id == entry.id);
    if (index < 0) return;
    _clinicalEntries[index] = entry;
    if (entry.kind == ClinicalEntryKind.treatment) _syncTreatmentReminder(entry);
    notifyListeners();
  }

  void removeClinicalEntry(String id) {
    final removed = _clinicalEntries.where((item) => item.id == id && item.kind == ClinicalEntryKind.treatment).firstOrNull;
    _clinicalEntries.removeWhere((item) => item.id == id);
    if (removed != null) unawaited(ReminderNotificationService.instance.cancel('doctor-treatment-$id'));
    notifyListeners();
  }


  void _syncTaskReminder(DoctorReminder value) {
    unawaited(ReminderNotificationService.instance.schedule(id: 'doctor-task-${value.id}', title: value.title, body: value.patientId == null ? value.category.label : '${value.category.label} • ${patientById(value.patientId!)?.name ?? 'Patient'}', scheduledAt: value.dueAt, enabled: !value.isCompleted));
  }

  void _syncPracticeReminder(DoctorPracticeRecord value) {
    final due = value.dueDate;
    final scheduledAt = due == null ? DateTime.now() : DateTime(due.year, due.month, due.day, 9);
    final active = due != null && value.status != 'Completed' && value.status != 'Paid';
    unawaited(ReminderNotificationService.instance.schedule(id: 'doctor-practice-${value.id}', title: '${value.kind.label} due: ${value.title}', body: 'A ${value.kind.label.toLowerCase()} item is due for ${patientById(value.patientId)?.name ?? 'your patient'}.', scheduledAt: scheduledAt, enabled: active));
  }

  bool hasAppointmentConflict(DoctorAppointment candidate) {
    if (candidate.durationMinutes <= 0) return true;
    final end = candidate.endDateTime;
    return _appointments.any((existing) {
      if (existing.id == candidate.id || existing.status == DoctorAppointmentStatus.cancelled || existing.status == DoctorAppointmentStatus.noShow || existing.status == DoctorAppointmentStatus.completed) return false;
      final existingEnd = existing.endDateTime;
      return candidate.dateTime.isBefore(existingEnd) && end.isAfter(existing.dateTime);
    });
  }

  void _syncAppointmentReminder(DoctorAppointment value) {
    final scheduledAt = value.reminderCustomAt ?? value.dateTime.subtract(Duration(minutes: value.reminderLeadMinutes));
    unawaited(ReminderNotificationService.instance.schedule(id: 'doctor-appointment-${value.id}', title: 'Appointment reminder: ${value.title}', body: 'An appointment is coming up for ${patientById(value.patientId)?.name ?? 'your patient'}.', scheduledAt: scheduledAt, enabled: value.reminderEnabled && !const [DoctorAppointmentStatus.cancelled, DoctorAppointmentStatus.completed, DoctorAppointmentStatus.noShow].contains(value.status)));
  }

  void _syncTreatmentReminder(DoctorClinicalEntry value) {
    final reminderDate = value.followUpDate ?? value.date;
    final target = value.followUpDate == null ? value.date : DateTime(reminderDate.year, reminderDate.month, reminderDate.day, 9);
    final scheduledAt = value.reminderCustomAt ?? target.subtract(Duration(minutes: value.reminderLeadMinutes));
    unawaited(ReminderNotificationService.instance.schedule(id: 'doctor-treatment-${value.id}', title: 'Treatment plan reminder: ${value.title}', body: 'A treatment plan is due for ${patientById(value.patientId)?.name ?? 'your patient'}.', scheduledAt: scheduledAt, enabled: value.reminderEnabled && !const ['Completed', 'Discontinued'].contains(value.status)));
  }

  void addReminder(DoctorReminder reminder) { _reminders.add(reminder); _syncTaskReminder(reminder); notifyListeners(); }
  void updateReminder(DoctorReminder reminder) {
    final index = _reminders.indexWhere((item) => item.id == reminder.id);
    if (index >= 0) { _reminders[index] = reminder; _syncTaskReminder(reminder); notifyListeners(); }
  }
  void removeReminder(String id) { _reminders.removeWhere((item) => item.id == id); unawaited(ReminderNotificationService.instance.cancel('doctor-task-$id')); notifyListeners(); }

  void addPracticeRecord(DoctorPracticeRecord record) { _practiceRecords.add(record); _syncPracticeReminder(record); notifyListeners(); }
  void updatePracticeRecord(DoctorPracticeRecord record) {
    final index = _practiceRecords.indexWhere((item) => item.id == record.id);
    if (index >= 0) { _practiceRecords[index] = record; notifyListeners(); }
  }
  void removePracticeRecord(String id) { _practiceRecords.removeWhere((item) => item.id == id); unawaited(ReminderNotificationService.instance.cancel('doctor-practice-$id')); notifyListeners(); }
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
