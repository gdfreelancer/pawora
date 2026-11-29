import 'package:flutter/foundation.dart';
import '../domain/doctor_models.dart';

class DoctorStore extends ChangeNotifier {
  DoctorStore._();
  static final DoctorStore instance = DoctorStore._();

  final List<DoctorPatient> _patients = [];
  final List<DoctorAppointment> _appointments = [];

  List<DoctorPatient> get patients => List.unmodifiable(_patients);
  List<DoctorAppointment> get appointments => List.unmodifiable(_appointments);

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
}
