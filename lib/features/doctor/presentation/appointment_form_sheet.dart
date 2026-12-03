import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/app_select_field.dart';
import '../../../core/widgets/app_date_field.dart';
import '../domain/doctor_models.dart';
import '../data/doctor_store.dart';
import '../../../core/notifications/record_reminder.dart';
import '../../../core/notifications/reminder_settings_store.dart';
import '../../../core/widgets/record_reminder_field.dart';
import '../../../core/widgets/app_date_time_range_field.dart';

class AppointmentFormSheet extends StatefulWidget {
  const AppointmentFormSheet({super.key, required this.patients, this.appointment});
  final List<DoctorPatient> patients;
  final DoctorAppointment? appointment;

  static Future<DoctorAppointment?> show(BuildContext context, {
    required List<DoctorPatient> patients, DoctorAppointment? appointment,
  }) => AppBottomSheet.show<DoctorAppointment>(context: context,
    builder: (_) => AppointmentFormSheet(patients: patients, appointment: appointment));

  @override
  State<AppointmentFormSheet> createState() => _AppointmentFormSheetState();
}

class _AppointmentFormSheetState extends State<AppointmentFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late String _patientId;
  late final TextEditingController _title;
  late final TextEditingController _reason;
  late final TextEditingController _notes;
  late DateTime _dateTime;
  late DateTime _endDateTime;
  int _duration = 30;
  bool _reminderEnabled = true;
  int _reminderLeadMinutes = 30;
  DateTime? _reminderCustomAt;

  @override
  void initState() {
    super.initState();
    final a = widget.appointment;
    _patientId = a?.patientId ?? widget.patients.first.id;
    _title = TextEditingController(text: a?.title ?? 'Consultation');
    _reason = TextEditingController(text: a?.reason ?? '');
    _notes = TextEditingController(text: a?.notes ?? '');
    _dateTime = a?.dateTime ?? DateTime.now().add(const Duration(hours: 1));
    _duration = a?.durationMinutes ?? ReminderSettingsStore.instance.defaultLeadMinutes;
    _endDateTime = a?.endDateTime ?? _dateTime.add(Duration(minutes: _duration));
    _reminderEnabled = a?.reminderEnabled ?? ReminderSettingsStore.instance.appointmentDefault;
    _reminderLeadMinutes = a?.reminderLeadMinutes ?? ReminderSettingsStore.instance.defaultLeadMinutes;
    _reminderCustomAt = a?.reminderCustomAt;
  }

  @override
  void dispose() { _title.dispose(); _reason.dispose(); _notes.dispose(); super.dispose(); }

  InputDecoration _dec(String label) => InputDecoration(labelText: label, filled: true,
    fillColor: AppColors.surfaceSoft, border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none));

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(context: context, initialDate: _dateTime,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)));
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_dateTime));
    if (time != null) setState(() => _dateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute));
    else setState(() => _dateTime = DateTime(date.year, date.month, date.day, _dateTime.hour, _dateTime.minute));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final duration = _endDateTime.difference(_dateTime).inMinutes;
    if (duration <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Appointment end time must be after its start time.')));
      return;
    }
    final old = widget.appointment;
    final candidate = DoctorAppointment(
      id: old?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      patientId: _patientId, title: _title.text.trim(), dateTime: _dateTime,
      durationMinutes: duration, reason: _reason.text.trim(), notes: _notes.text.trim(),
      status: old?.status ?? DoctorAppointmentStatus.scheduled,
      statusName: old?.statusName,
      reminderEnabled: _reminderEnabled,
      reminderLeadMinutes: _reminderLeadMinutes,
      reminderCustomAt: _reminderCustomAt,
    );
    if (DoctorStore.instance.hasAppointmentConflict(candidate)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('This time overlaps another active appointment. Choose a different time.')));
      return;
    }
    Navigator.pop(context, candidate);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg,
      MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg),
    child: Form(key: _formKey, child: SingleChildScrollView(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text(widget.appointment == null ? 'New appointment' : 'Edit appointment',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: AppSpacing.md),
        AppSelectField<String>(
          label: 'Patient', value: _patientId,
          items: widget.patients.map((p) => p.id).toList(),
          itemLabel: (id) { final p = widget.patients.firstWhere((p) => p.id == id); return '${p.name} • ${p.ownerName}'; },
          onChanged: (v) => setState(() => _patientId = v),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(controller: _title, decoration: _dec('Appointment type'),
          validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(controller: _reason, decoration: _dec('Reason / concern'), maxLines: 2),
        const SizedBox(height: AppSpacing.sm),
        AppDateTimeRangeField(start: _dateTime, end: _endDateTime,
          onChanged: (range) => setState(() {
            _dateTime = range.start;
            _endDateTime = range.end;
            _duration = range.end.difference(range.start).inMinutes;
          })),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(controller: _notes, decoration: _dec('Notes'), maxLines: 2),
        const SizedBox(height: AppSpacing.md),
        RecordReminderField(value: RecordReminder(enabled: _reminderEnabled, leadMinutes: _reminderLeadMinutes, customAt: _reminderCustomAt), targetLabel: 'appointment time', onChanged: (v) => setState(() { _reminderEnabled = v.enabled; _reminderLeadMinutes = v.leadMinutes ?? _reminderLeadMinutes; _reminderCustomAt = v.customAt; })),
        const SizedBox(height: AppSpacing.md),
        PrimaryButton(label: widget.appointment == null ? 'Create appointment' : 'Save changes',
          leading: const Icon(LucideIcons.check, size: 18), onPressed: _save),
      ],
    ))),
  );
}
