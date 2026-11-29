enum PracticeRecordKind { vital, vaccination, laboratory, preventive, invoice }

extension PracticeRecordKindLabel on PracticeRecordKind {
  String get label => switch (this) {
    PracticeRecordKind.vital => 'Vitals',
    PracticeRecordKind.vaccination => 'Vaccinations',
    PracticeRecordKind.laboratory => 'Lab results',
    PracticeRecordKind.preventive => 'Preventive care',
    PracticeRecordKind.invoice => 'Invoices',
  };
}

class DoctorPracticeRecord {
  DoctorPracticeRecord({
    required this.id, required this.patientId, required this.kind,
    required this.title, required this.date, this.detail = '',
    this.result = '', this.status = 'Recorded', this.amount = 0,
    this.dueDate,
  });
  final String id;
  final String patientId;
  final PracticeRecordKind kind;
  String title;
  DateTime date;
  String detail;
  String result;
  String status;
  double amount;
  DateTime? dueDate;
  DoctorPracticeRecord copyWith({String? status}) => DoctorPracticeRecord(
    id:id, patientId:patientId, kind:kind, title:title, date:date,
    detail:detail, result:result, status:status ?? this.status,
    amount:amount, dueDate:dueDate,
  );
}

class DoctorPracticeProfile {
  DoctorPracticeProfile({
    this.doctorName = '', this.clinicName = '', this.phone = '',
    this.email = '', this.address = '', this.hours = '',
    this.services = '', this.fees = '',
  });
  String doctorName, clinicName, phone, email, address, hours, services, fees;
}
