import 'package:flutter/foundation.dart';
import '../domain/health_models.dart';
class HealthStore extends ChangeNotifier {
 HealthStore._(); static final instance=HealthStore._();
 final List<Appointment> _appointments=[]; final List<Treatment> _treatments=[]; final List<WeightEntry> _weights=[]; final List<VitalEntry> _vitals=[]; final List<Vaccination> _vaccinations=[]; final List<MedicalRecord> _records=[];
 List<Appointment> get appointments=>List.unmodifiable(_appointments); List<Treatment> get treatments=>List.unmodifiable(_treatments); List<WeightEntry> get weights=>List.unmodifiable(_weights); List<VitalEntry> get vitals=>List.unmodifiable(_vitals); List<Vaccination> get vaccinations=>List.unmodifiable(_vaccinations); List<MedicalRecord> get records=>List.unmodifiable(_records);
 void addAppointment(Appointment v){_appointments.add(v);notifyListeners();}
 void updateAppointment(Appointment v){final i=_appointments.indexWhere((e)=>e.id==v.id);if(i>=0){_appointments[i]=v;notifyListeners();}}
 void addTreatment(Treatment v){_treatments.add(v);notifyListeners();}
 void updateTreatment(Treatment v){final i=_treatments.indexWhere((e)=>e.id==v.id);if(i>=0){_treatments[i]=v;notifyListeners();}}
 void addWeight(WeightEntry v){_weights.add(v);notifyListeners();}
 void addVital(VitalEntry v){_vitals.add(v);notifyListeners();}
 void addVaccination(Vaccination v){_vaccinations.add(v);notifyListeners();}
 void addRecord(MedicalRecord v){_records.add(v);notifyListeners();}
}
