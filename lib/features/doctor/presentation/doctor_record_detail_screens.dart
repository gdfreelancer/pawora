import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/pawora_card.dart';
import '../data/doctor_store.dart';
import '../domain/doctor_models.dart';
import '../domain/clinical_models.dart';
import 'patient_detail_screen.dart';
import 'patient_form_sheet.dart';
import 'appointment_form_sheet.dart';
import 'clinical_entry_form_sheet.dart';

class DoctorAppointmentDetailScreen extends StatelessWidget {
  const DoctorAppointmentDetailScreen({super.key, required this.appointmentId});
  final String appointmentId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DoctorStore.instance,
    builder: (context, _) {
      final store = DoctorStore.instance;
      final appointment = store.appointments.where((a) => a.id == appointmentId).firstOrNull;
      if (appointment == null) return const Scaffold(body: Center(child: Text('Appointment not found')));
      final patient = store.patientById(appointment.patientId);
      final treatments = store.clinicalEntries.where((e) => e.patientId == appointment.patientId && e.kind == ClinicalEntryKind.treatment).toList()
        ..sort((a,b) => b.date.compareTo(a.date));
      return Scaffold(
        appBar: AppBar(title: const Text('Appointment details'), actions: [
          IconButton(tooltip: 'Edit appointment', onPressed: patient == null ? null : () async {
            final value = await AppointmentFormSheet.show(context, patients: store.patients, appointment: appointment);
            if (value != null) store.updateAppointment(value);
          }, icon: const Icon(LucideIcons.pencil, color: AppColors.primary)),
        ]),
        body: ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
          _DetailCard(title: appointment.title, subtitle: '${_dateTime(context, appointment.dateTime)} – ${_dateTime(context, appointment.endDateTime)}', rows: [
            _DetailRow('Status', appointment.statusName ?? appointment.status.label),
            _DetailRow('Start', _dateTime(context, appointment.dateTime)),
            _DetailRow('End', _dateTime(context, appointment.endDateTime)),
            _DetailRow('Duration', '${appointment.durationMinutes} minutes'),
            _DetailRow('Reason / concern', _value(appointment.reason)),
            _DetailRow('Notes', _value(appointment.notes)),
            _DetailRow('Reminder', appointment.reminderEnabled ? _reminderLabel(appointment.reminderLeadMinutes, appointment.reminderCustomAt) : 'Disabled'),
          ]),
          PaworaCard(child: SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, title: const Text('Appointment reminder', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)), subtitle: const Text('Enable or disable this local notification', style: TextStyle(fontSize: 12, color: AppColors.textMuted)), value: appointment.reminderEnabled, activeTrackColor: AppColors.primary, onChanged: (enabled) => store.updateAppointment(DoctorAppointment(id: appointment.id, patientId: appointment.patientId, title: appointment.title, dateTime: appointment.dateTime, durationMinutes: appointment.durationMinutes, reason: appointment.reason, notes: appointment.notes, status: appointment.status, statusName: appointment.statusName, reminderEnabled: enabled, reminderLeadMinutes: appointment.reminderLeadMinutes, reminderCustomAt: appointment.reminderCustomAt)))),
          const SizedBox(height: AppSpacing.md),
          const SizedBox(height: AppSpacing.lg),
          _Section(title: 'Patient', count: patient == null ? 'Unavailable' : patient.name),
          const SizedBox(height: AppSpacing.sm),
          if (patient == null) const Text('This patient profile is no longer available.', style: TextStyle(color: AppColors.textMuted))
          else _LinkedCard(title: patient.name, subtitle: '${patient.speciesLabel} • ${patient.ownerName}', onTap: () => _openPatient(context, patient.id)),
          const SizedBox(height: AppSpacing.lg),
          _Section(title: 'Patient treatment plans', count: '${treatments.length}'),
          const SizedBox(height: AppSpacing.sm),
          if (treatments.isEmpty) const Text('No treatment plans linked to this patient yet.', style: TextStyle(color: AppColors.textMuted))
          else ...treatments.map((entry) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _LinkedCard(title: entry.title, subtitle: '${entry.medicine} • ${entry.status}', onTap: () => _openTreatment(context, entry.id)),
          )),
        ]),
      );
    },
  );
}

class DoctorTreatmentDetailScreen extends StatelessWidget {
  const DoctorTreatmentDetailScreen({super.key, required this.entryId});
  final String entryId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DoctorStore.instance,
    builder: (context, _) {
      final store = DoctorStore.instance;
      final entry = store.clinicalEntries.where((e) => e.id == entryId && e.kind == ClinicalEntryKind.treatment).firstOrNull;
      if (entry == null) return const Scaffold(body: Center(child: Text('Treatment plan not found')));
      final patient = store.patientById(entry.patientId);
      final appointments = store.appointments.where((a) => a.patientId == entry.patientId).toList()
        ..sort((a,b) => b.dateTime.compareTo(a.dateTime));
      return Scaffold(
        appBar: AppBar(title: const Text('Treatment plan details'), actions: [
          IconButton(tooltip: 'Edit treatment plan', onPressed: () async {
            final value = await ClinicalEntryFormSheet.show(context, kind: ClinicalEntryKind.treatment, patients: store.patients, entry: entry);
            if (value != null) store.updateClinicalEntry(value);
          }, icon: const Icon(LucideIcons.pencil, color: AppColors.primary)),
        ]),
        body: ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
          _DetailCard(title: entry.title, subtitle: '${_dateTime(context, entry.date)} – ${_dateTime(context, entry.endDateTime)}', rows: [
            _DetailRow('Start', _dateTime(context, entry.date)),
            _DetailRow('End', _dateTime(context, entry.endDateTime)),
            _DetailRow('Status', entry.status),
            _DetailRow('Diagnosis', _value(entry.diagnosis)),
            _DetailRow('Medicine / treatment', _value(entry.medicine)),
            _DetailRow('Dosage', _value(entry.dosage)),
            _DetailRow('Frequency', _value(entry.frequency)),
            _DetailRow('Duration', _value(entry.duration)),
            _DetailRow('Instructions', _value(entry.instructions)),
            _DetailRow('Side effects', _value(entry.sideEffects)),
            _DetailRow('Milestones', _value(entry.milestones)),
            _DetailRow('Follow-up', entry.followUpDate == null ? 'Not scheduled' : '${entry.followUpDate!.day}/${entry.followUpDate!.month}/${entry.followUpDate!.year}'),
            _DetailRow('Notes', _value(entry.notes)),
            _DetailRow('Reminder', entry.reminderEnabled ? _reminderLabel(entry.reminderLeadMinutes, entry.reminderCustomAt) : 'Disabled'),
          ]),
          PaworaCard(child: SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, title: const Text('Treatment plan reminder', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)), subtitle: const Text('Enable or disable this local notification', style: TextStyle(fontSize: 12, color: AppColors.textMuted)), value: entry.reminderEnabled, activeTrackColor: AppColors.primary, onChanged: (enabled) => store.updateClinicalEntry(entry.copyWith(reminderEnabled: enabled)))),
          const SizedBox(height: AppSpacing.md),
          const SizedBox(height: AppSpacing.lg),
          _Section(title: 'Patient', count: patient == null ? 'Unavailable' : patient.name),
          const SizedBox(height: AppSpacing.sm),
          if (patient == null) const Text('This patient profile is no longer available.', style: TextStyle(color: AppColors.textMuted))
          else _LinkedCard(title: patient.name, subtitle: '${patient.speciesLabel} • ${patient.ownerName}', onTap: () => _openPatient(context, patient.id)),
          const SizedBox(height: AppSpacing.lg),
          _Section(title: 'Related appointments', count: '${appointments.length}'),
          const SizedBox(height: AppSpacing.sm),
          if (appointments.isEmpty) const Text('No appointments linked to this patient yet.', style: TextStyle(color: AppColors.textMuted))
          else ...appointments.map((a) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _LinkedCard(title: a.title, subtitle: _dateTime(context, a.dateTime), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DoctorAppointmentDetailScreen(appointmentId: a.id)))),
          )),
        ]),
      );
    },
  );
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.title, required this.subtitle, required this.rows});
  final String title, subtitle;
  final List<_DetailRow> rows;
  @override
  Widget build(BuildContext context) => PaworaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.text)),
    const SizedBox(height: 4),
    Text(subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
    const Divider(height: AppSpacing.lg),
    ...rows.map((row) => Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(row.label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w700)),
      const SizedBox(height: 3),
      Text(row.value, style: const TextStyle(color: AppColors.text, height: 1.35)),
    ]))),
  ]));
}

class _DetailRow {
  const _DetailRow(this.label, this.value);
  final String label, value;
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.count});
  final String title, count;
  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900))),
    Text(count, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
  ]);
}

class _LinkedCard extends StatelessWidget {
  const _LinkedCard({required this.title, required this.subtitle, required this.onTap});
  final String title, subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(16), child: PaworaCard(child: Row(children: [
    const Icon(LucideIcons.link, color: AppColors.primary),
    const SizedBox(width: AppSpacing.sm),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
      Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
    ])),
    const Icon(LucideIcons.chevronRight, color: AppColors.textMuted),
  ])));
}

String _value(String value) => value.trim().isEmpty ? 'Not added' : value;
String _reminderLabel(int minutes, DateTime? custom) => custom != null ? 'Enabled • ${custom.day}/${custom.month}/${custom.year} at ${custom.hour.toString().padLeft(2, '0')}:${custom.minute.toString().padLeft(2, '0')}' : 'Enabled • $minutes minutes before';
String _dateTime(BuildContext context, DateTime value) => '${value.day}/${value.month}/${value.year} • ${TimeOfDay.fromDateTime(value).format(context)}';

void _openPatient(BuildContext context, String id) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => PatientDetailScreen(patientId: id)));
}

void _openTreatment(BuildContext context, String id) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => DoctorTreatmentDetailScreen(entryId: id)));
}


class DoctorClinicalEntryDetailScreen extends StatelessWidget {
  const DoctorClinicalEntryDetailScreen({super.key, required this.entryId});
  final String entryId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DoctorStore.instance,
    builder: (context, _) {
      final store = DoctorStore.instance;
      final entry = store.clinicalEntries.where((item) => item.id == entryId).firstOrNull;
      if (entry == null) return const Scaffold(body: Center(child: Text('Clinical record not found')));
      final patient = store.patientById(entry.patientId);
      return Scaffold(
        appBar: AppBar(title: Text('${entry.kind.singular} details'), actions: [
          IconButton(tooltip: 'Edit record', icon: const Icon(LucideIcons.pencil, color: AppColors.primary), onPressed: patient == null ? null : () async {
            final updated = await ClinicalEntryFormSheet.show(context, kind: entry.kind, patients: store.patients, entry: entry);
            if (updated != null) store.updateClinicalEntry(updated);
          }),
        ]),
        body: ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
          _DetailCard(title: entry.title, subtitle: '${entry.date.day}/${entry.date.month}/${entry.date.year}', rows: [
            _DetailRow('Diagnosis', _value(entry.diagnosis)),
            _DetailRow('Symptoms', _value(entry.symptoms)),
            _DetailRow('Findings / results', _value(entry.findings)),
            _DetailRow('Assessment and plan', _value(entry.plan)),
            _DetailRow('Medicine / treatment', _value(entry.medicine)),
            _DetailRow('Dosage', _value(entry.dosage)),
            _DetailRow('Frequency', _value(entry.frequency)),
            _DetailRow('Duration', _value(entry.duration)),
            _DetailRow('Instructions', _value(entry.instructions)),
            _DetailRow('Side effects', _value(entry.sideEffects)),
            _DetailRow('Treatment milestones', _value(entry.milestones)),
            _DetailRow('Status', entry.status),
            _DetailRow('Follow-up', entry.followUpDate == null ? 'Not scheduled' : '${entry.followUpDate!.day}/${entry.followUpDate!.month}/${entry.followUpDate!.year}'),
            _DetailRow('Prescriber', _value(entry.prescriber)),
            _DetailRow('Refills', _value(entry.refills)),
            _DetailRow('Attachment reference', _value(entry.attachmentReference)),
            _DetailRow('Notes', _value(entry.notes)),
          ]),
          if (patient != null) ...[
            const SizedBox(height: AppSpacing.md),
            _LinkedCard(title: patient.name, subtitle: '${patient.speciesLabel} • ${patient.ownerName}', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PatientDetailScreen(patientId: patient.id)))),
          ],
        ]),
      );
    },
  );
}
