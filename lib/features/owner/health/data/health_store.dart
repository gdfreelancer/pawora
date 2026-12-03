import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/notifications/reminder_notification_service.dart';
import '../domain/health_models.dart';

class HealthStore extends ChangeNotifier {
  HealthStore._();
  static final instance = HealthStore._();

  final List<Appointment> _appointments = [];
  final List<Treatment> _treatments = [];
  final List<WeightEntry> _weights = [];
  final List<VitalEntry> _vitals = [];
  final List<Vaccination> _vaccinations = [];
  final List<MedicalRecord> _records = [];

  List<Appointment> get appointments => List.unmodifiable(_appointments);
  List<Treatment> get treatments => List.unmodifiable(_treatments);
  List<WeightEntry> get weights => List.unmodifiable(_weights);
  List<VitalEntry> get vitals => List.unmodifiable(_vitals);
  List<Vaccination> get vaccinations => List.unmodifiable(_vaccinations);
  List<MedicalRecord> get records => List.unmodifiable(_records);

  void addAppointment(Appointment value) { _appointments.add(value); _syncAppointmentReminder(value); notifyListeners(); }
  void removeAppointment(String id) { _appointments.removeWhere((item) => item.id == id); for (var i=0;i<_treatments.length;i++) { if (_treatments[i].appointmentId==id) _treatments[i]=_treatments[i].copyWith(clearAppointmentId:true); } unawaited(ReminderNotificationService.instance.cancel('owner-appointment-$id')); notifyListeners(); }
  void updateAppointment(Appointment value) {
    final index = _appointments.indexWhere((item) => item.id == value.id);
    if (index < 0) return;
    _appointments[index] = value;
    _syncAppointmentReminder(value);
    notifyListeners();
  }
  void addTreatment(Treatment value) { _treatments.add(value); _syncTreatmentReminder(value); notifyListeners(); }
  void removeTreatment(String id) { _treatments.removeWhere((item) => item.id == id); unawaited(ReminderNotificationService.instance.cancel('owner-treatment-$id')); notifyListeners(); }
  void updateTreatment(Treatment value) {
    final index = _treatments.indexWhere((item) => item.id == value.id);
    if (index < 0) return;
    _treatments[index] = value;
    _syncTreatmentReminder(value);
    notifyListeners();
  }
  void addWeight(WeightEntry value) { _weights.add(value); notifyListeners(); }
  void updateWeight(WeightEntry value) { final i = _weights.indexWhere((item) => item.id == value.id); if (i < 0) return; _weights[i] = value; notifyListeners(); }
  void removeWeight(String id) { _weights.removeWhere((item) => item.id == id); notifyListeners(); }
  void addVital(VitalEntry value) { _vitals.add(value); notifyListeners(); }
  void updateVital(VitalEntry value) { final i = _vitals.indexWhere((item) => item.id == value.id); if (i < 0) return; _vitals[i] = value; notifyListeners(); }
  void removeVital(String id) { _vitals.removeWhere((item) => item.id == id); notifyListeners(); }
  void addVaccination(Vaccination value) { _vaccinations.add(value); _syncVaccinationReminder(value); notifyListeners(); }
  void updateVaccination(Vaccination value) { final i = _vaccinations.indexWhere((item) => item.id == value.id); if (i < 0) return; _vaccinations[i] = value; _syncVaccinationReminder(value); notifyListeners(); }
  void removeVaccination(String id) { _vaccinations.removeWhere((item) => item.id == id); unawaited(ReminderNotificationService.instance.cancel('owner-vaccination-${id}')); notifyListeners(); }
  void addRecord(MedicalRecord value) { _records.add(value); notifyListeners(); }
  void updateRecord(MedicalRecord value) { final i = _records.indexWhere((item) => item.id == value.id); if (i < 0) return; _records[i] = value; notifyListeners(); }
  void removeRecord(String id) { _records.removeWhere((item) => item.id == id); notifyListeners(); }


  void _syncVaccinationReminder(Vaccination value) {\n    final due = value.nextDue;\n    final scheduledAt = due == null ? DateTime.now() : DateTime(due.year, due.month, due.day, 9);\n    unawaited(ReminderNotificationService.instance.schedule(id: 'owner-vaccination-${value.id}', title: 'Vaccination due: ${value.name}', body: 'A vaccination is due for your pet.', scheduledAt: scheduledAt, enabled: due != null));\n  }\n\n  void _syncAppointmentReminder(Appointment value) {
    final scheduledAt = value.reminderCustomAt ?? value.dateTime.subtract(Duration(minutes: value.reminderLeadMinutes));
    unawaited(ReminderNotificationService.instance.schedule(id: 'owner-appointment-${value.id}', title: 'Appointment reminder: ${value.type}', body: 'Your pet appointment is coming up.', scheduledAt: scheduledAt, enabled: value.reminderEnabled));
  }

  void _syncTreatmentReminder(Treatment value) {
    final target = value.startDate;
    final scheduledAt = value.reminderCustomAt ?? target.subtract(Duration(minutes: value.reminderLeadMinutes));
    unawaited(ReminderNotificationService.instance.schedule(id: 'owner-treatment-${value.id}', title: 'Treatment plan reminder: ${value.name}', body: 'Your pet treatment plan is scheduled to start.', scheduledAt: scheduledAt, enabled: value.reminderEnabled));
  }

  /// Removes every health record belonging to a deleted pet.
  void removePetRecords(String petId) {
    final before = _appointments.length + _treatments.length + _weights.length +
        _vitals.length + _vaccinations.length + _records.length;
    for (final item in _appointments.where((item) => item.petId == petId)) { unawaited(ReminderNotificationService.instance.cancel('owner-appointment-${item.id}')); }
    for (final item in _treatments.where((item) => item.petId == petId)) { unawaited(ReminderNotificationService.instance.cancel('owner-treatment-${item.id}')); }\n    for (final item in _vaccinations.where((item) => item.petId == petId)) { unawaited(ReminderNotificationService.instance.cancel('owner-vaccination-${item.id}')); }
    _appointments.removeWhere((item) => item.petId == petId);
    _treatments.removeWhere((item) => item.petId == petId);
    _weights.removeWhere((item) => item.petId == petId);
    _vitals.removeWhere((item) => item.petId == petId);
    _vaccinations.removeWhere((item) => item.petId == petId);
    _records.removeWhere((item) => item.petId == petId);
    final after = _appointments.length + _treatments.length + _weights.length +
        _vitals.length + _vaccinations.length + _records.length;
    if (before != after) notifyListeners();
  }
}
