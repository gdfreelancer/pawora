enum DoctorReminderCategory { appointment, followUp, vaccination, preventiveCare, payment, general }

extension DoctorReminderCategoryLabel on DoctorReminderCategory {
  String get label => switch (this) {
    DoctorReminderCategory.appointment => 'Appointment',
    DoctorReminderCategory.followUp => 'Follow-up',
    DoctorReminderCategory.vaccination => 'Vaccination',
    DoctorReminderCategory.preventiveCare => 'Preventive care',
    DoctorReminderCategory.payment => 'Payment',
    DoctorReminderCategory.general => 'General',
  };
}

class DoctorReminder {
  DoctorReminder({
    required this.id, required this.title, required this.dueAt,
    required this.category, this.patientId, this.notes = '', this.isCompleted = false,
  });
  final String id;
  String title;
  DateTime dueAt;
  DoctorReminderCategory category;
  String? patientId;
  String notes;
  bool isCompleted;
  DoctorReminder copyWith({String? title, DateTime? dueAt, DoctorReminderCategory? category, String? patientId, String? notes, bool? isCompleted}) => DoctorReminder(
    id:id, title:title ?? this.title, dueAt:dueAt ?? this.dueAt,
    category:category ?? this.category, patientId:patientId ?? this.patientId,
    notes:notes ?? this.notes, isCompleted:isCompleted ?? this.isCompleted,
  );
}
