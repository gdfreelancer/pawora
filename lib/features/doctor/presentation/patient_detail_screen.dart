import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/pawora_card.dart';
import '../../../core/widgets/app_record_actions.dart';
import '../../../core/widgets/app_select_field.dart';
import '../../../core/data/status_catalog_store.dart';
import '../../../core/widgets/section_title.dart';
import '../data/doctor_store.dart';
import '../domain/doctor_models.dart';
import '../domain/clinical_models.dart';
import 'patient_form_sheet.dart';
import 'appointment_form_sheet.dart';
import 'clinical_entry_form_sheet.dart';
import 'doctor_clinical_screen.dart';
import 'doctor_record_detail_screens.dart';

class PatientDetailScreen extends StatefulWidget {
  const PatientDetailScreen({super.key, required this.patientId});
  final String patientId;

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen> {
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DoctorStore.instance,
    builder: (context, _) {
      final patient = DoctorStore.instance.patientById(widget.patientId);
      if (patient == null) return const Scaffold(body: Center(child: Text('Patient not found')));
      final appointments = DoctorStore.instance.appointments.where((a) => a.patientId == patient.id).toList()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
      return Scaffold(
        appBar: AppBar(title: Text(patient.name), actions: [
          IconButton(tooltip: 'Edit patient', onPressed: () async {
            final updated = await PatientFormSheet.show(context, patient: patient);
            if (updated != null) DoctorStore.instance.updatePatient(updated);
          }, icon: const Icon(LucideIcons.pencil, color: AppColors.primary)),
        ]),
        body: ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
          PaworaCard(child: Row(children: [
            Container(width: 62, height: 62, decoration: const BoxDecoration(
              color: AppColors.primarySoft, shape: BoxShape.circle),
              child: const Icon(LucideIcons.pawPrint, color: AppColors.primary, size: 28)),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(patient.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.text)),
              Text('${patient.speciesLabel} • ${patient.breed.isEmpty ? 'Breed not added' : patient.breed}',
                style: const TextStyle(color: AppColors.textMuted)),
              Text('${patient.gender} • ${patient.ageLabel}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ])),
          ])),
          const SizedBox(height: AppSpacing.sm),
          PaworaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Expanded(child: Text('Patient profile completeness', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text))),
              Text('${patient.profileCompletion}%', style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.primary)),
            ]),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: patient.profileCompletion / 100, minHeight: 7, borderRadius: BorderRadius.circular(8), backgroundColor: AppColors.surfaceSoft, color: AppColors.primary),
            const SizedBox(height: 5),
            const Text('Add missing details to keep the clinical profile useful.', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
          ])),
          const SizedBox(height: AppSpacing.lg),
          const SectionTitle(title: 'Owner / guardian'),
          const SizedBox(height: AppSpacing.sm),
          PaworaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _InfoLine(icon: LucideIcons.userRound, label: patient.ownerName),
            _InfoLine(icon: LucideIcons.phone, label: patient.ownerPhone.isEmpty ? 'Phone not added' : patient.ownerPhone),
            _InfoLine(icon: LucideIcons.mail, label: patient.ownerEmail.isEmpty ? 'Email not added' : patient.ownerEmail),
            if (patient.emergencyContact.isNotEmpty) _InfoLine(icon: LucideIcons.shieldAlert,
              label: '${patient.emergencyContact} • ${patient.emergencyPhone}'),
          ])),
          const SizedBox(height: AppSpacing.lg),
          const SectionTitle(title: 'Patient details'),
          const SizedBox(height: AppSpacing.sm),
          PaworaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _InfoLine(icon: LucideIcons.palette, label: patient.color.isEmpty ? 'Color not added' : patient.color),
            _InfoLine(icon: LucideIcons.scale, label: patient.weightKg == null ? 'Weight not added' : '${patient.weightKg} kg'),
            _InfoLine(icon: LucideIcons.fingerprint, label: patient.microchip.isEmpty ? 'Microchip not added' : patient.microchip),
            _InfoLine(icon: LucideIcons.alertCircle, label: patient.allergies.isEmpty ? 'No allergies recorded' : patient.allergies),
            _InfoLine(icon: LucideIcons.notebookText, label: patient.medicalNotes.isEmpty ? 'No clinical notes' : patient.medicalNotes),
            _InfoLine(icon: LucideIcons.stickyNote, label: patient.notes.isEmpty ? 'No additional notes' : patient.notes),
          ])),
          const SizedBox(height: AppSpacing.lg),
          SectionTitle(title: 'Appointment history', actionLabel: '${appointments.length}'),
          const SizedBox(height: AppSpacing.sm),
          if (appointments.isEmpty) const Text('No appointments recorded yet.', style: TextStyle(color: AppColors.textMuted))
          else ...appointments.map((a) => Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: InkWell(onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DoctorAppointmentDetailScreen(appointmentId: a.id))), child: PaworaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children:[Expanded(child:Text(a.title,style:const TextStyle(fontWeight:FontWeight.w800,color:AppColors.text))),AppRecordActions(onEdit:() async {final updated=await AppointmentFormSheet.show(context,patients:DoctorStore.instance.patients,appointment:a);if(updated!=null)DoctorStore.instance.updateAppointment(updated);},onDelete:()=>DoctorStore.instance.removeAppointment(a.id))]),
              const SizedBox(height: 4),
              Text('${a.dateTime.day}/${a.dateTime.month}/${a.dateTime.year} • ${TimeOfDay.fromDateTime(a.dateTime).format(context)}',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
              SizedBox(width: 190, child: AppSelectField<String>(
                label: 'Update status',
                value: StatusCatalogStore.instance.appointmentStatuses.contains(a.statusName ?? a.status.label) ? (a.statusName ?? a.status.label) : StatusCatalogStore.instance.appointmentStatuses.first,
                items: StatusCatalogStore.instance.appointmentStatuses,
                itemLabel: (status) => status,
                onChanged: (status) => DoctorStore.instance.updateAppointment(DoctorAppointment(
                  id: a.id, patientId: a.patientId, title: a.title, dateTime: a.dateTime,
                  durationMinutes: a.durationMinutes, reason: a.reason, notes: a.notes, status: a.status, statusName: status, reminderEnabled: a.reminderEnabled, reminderLeadMinutes: a.reminderLeadMinutes, reminderCustomAt: a.reminderCustomAt,
                )),
              )),
            ]))))),
          const SizedBox(height: AppSpacing.lg),
          SectionTitle(title: 'Treatment plans', actionLabel: '${DoctorStore.instance.clinicalEntries.where((e) => e.patientId == patient.id && e.kind == ClinicalEntryKind.treatment).length}'),
          const SizedBox(height: AppSpacing.sm),
          ...DoctorStore.instance.clinicalEntries.where((e) => e.patientId == patient.id && e.kind == ClinicalEntryKind.treatment).map((entry) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: InkWell(onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DoctorTreatmentDetailScreen(entryId: entry.id))),
              child: PaworaCard(child: Row(children: [
                const Icon(LucideIcons.heartPulse, color: AppColors.primary), const SizedBox(width: AppSpacing.sm),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(entry.title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
                  Text('${entry.medicine} • ${entry.status}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                ])), const Icon(LucideIcons.chevronRight, color: AppColors.textMuted),
              ]))),
          )),
          const SizedBox(height: AppSpacing.lg),
          SectionTitle(
            title: 'Medical records & clinical notes',
            actionLabel: '${DoctorStore.instance.clinicalEntries.where((e) => e.patientId == patient.id && e.kind != ClinicalEntryKind.treatment).length}',
          ),
          const SizedBox(height: AppSpacing.sm),
          ...DoctorStore.instance.clinicalEntries.where((e) => e.patientId == patient.id && e.kind != ClinicalEntryKind.treatment).map((entry) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: PaworaCard(child: Row(children: [
              Expanded(child: InkWell(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => entry.kind == ClinicalEntryKind.prescription
                  ? PrescriptionPreviewScreen(entry: entry, patient: patient)
                  : DoctorClinicalEntryDetailScreen(entryId: entry.id))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(entry.title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
                  Text('${entry.kind.singular} • ${entry.date.day}/${entry.date.month}/${entry.date.year}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                  if (entry.diagnosis.isNotEmpty) Text(entry.diagnosis, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                ]),
              )),
              AppRecordActions(
                onEdit: () async {
                  final updated = await ClinicalEntryFormSheet.show(context, kind: entry.kind, patients: DoctorStore.instance.patients, entry: entry);
                  if (updated != null) DoctorStore.instance.updateClinicalEntry(updated);
                },
                onDelete: () => DoctorStore.instance.removeClinicalEntry(entry.id),
              ),
            ])),
          )),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(width: double.infinity, child: ElevatedButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => DoctorClinicalScreen(initialPatientId: patient.id),
            )),
            icon: const Icon(LucideIcons.fileText, size: 18),
            label: const Text('Open clinical file'),
          )),
          const SizedBox(height: AppSpacing.xl),
          OutlinedButton.icon(
            onPressed: () async {
              final confirmed = await AppDeleteConfirmation.show(
                context,
                title: 'Remove patient?',
                message: 'This also removes this patient’s locally stored appointments and clinical records.',
                confirmLabel: 'Remove',
              );
              if (confirmed == true && mounted) {
                DoctorStore.instance.removePatient(patient.id);
                Navigator.pop(context);
              }
            },
            icon: const Icon(LucideIcons.trash2, size: 18), label: const Text('Remove patient'),
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
          ),
        ]),
      );
    },
  );
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: AppColors.primary, size: 17),
      const SizedBox(width: AppSpacing.sm),
      Expanded(child: Text(label, style: const TextStyle(color: AppColors.text, height: 1.35))),
    ]),
  );
}
