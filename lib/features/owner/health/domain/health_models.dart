enum CareStatus { upcoming, confirmed, checkedIn, inProgress, active, completed, cancelled, missed, rescheduled }
class Appointment {
 Appointment({required this.id,required this.petId,required this.type,required this.dateTime,required this.reason,this.clinic='',this.vetName='',this.fee,this.notes='',this.status=CareStatus.upcoming,this.statusName});
 final String id,petId,type,reason,clinic,vetName,notes; final DateTime dateTime; final double? fee; final CareStatus status; final String? statusName;
}
class Treatment {
 Treatment({required this.id,required this.petId,required this.name,required this.dosage,required this.frequency,required this.startDate,required this.endDate,this.instructions='',this.diagnosis='',this.notes='',this.status=CareStatus.active,this.statusName,this.takenDays=const {},this.missedDays=const {}});
 final String id,petId,name,dosage,frequency,instructions,diagnosis,notes; final DateTime startDate,endDate; final CareStatus status; final String? statusName; final Set<String> takenDays,missedDays;
 Treatment copyWith({CareStatus? status,String? statusName,Set<String>? takenDays,Set<String>? missedDays})=>Treatment(id:id,petId:petId,name:name,dosage:dosage,frequency:frequency,startDate:startDate,endDate:endDate,instructions:instructions,diagnosis:diagnosis,notes:notes,status:status??this.status,statusName:statusName??this.statusName,takenDays:takenDays??this.takenDays,missedDays:missedDays??this.missedDays);
}
class WeightEntry { WeightEntry({required this.id,required this.petId,required this.kg,required this.date,this.note=''}); final String id,petId,note; final double kg; final DateTime date; }
class VitalEntry { VitalEntry({required this.id,required this.petId,required this.date,this.temperatureC,this.heartRate,this.respiratoryRate,this.appetite='',this.waterIntake='',this.stool='',this.sleepHours,this.notes=''}); final String id,petId,appetite,waterIntake,stool,notes; final DateTime date; final double? temperatureC,sleepHours; final int? heartRate,respiratoryRate; }
class Vaccination { Vaccination({required this.id,required this.petId,required this.name,required this.administeredOn,this.nextDue,this.dose='',this.veterinarian='',this.notes=''}); final String id,petId,name,dose,veterinarian,notes; final DateTime administeredOn; final DateTime? nextDue; }
class MedicalRecord { MedicalRecord({required this.id,required this.petId,required this.type,required this.title,required this.date,this.diagnosis='',this.symptoms='',this.treatment='',this.veterinarian='',this.notes=''}); final String id,petId,type,title,diagnosis,symptoms,treatment,veterinarian,notes; final DateTime date; }
