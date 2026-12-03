import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/pawora_card.dart';
import '../../../core/widgets/app_record_actions.dart';
import '../../../core/widgets/section_title.dart';
import '../data/doctor_store.dart';
import '../domain/clinical_models.dart';
import '../domain/doctor_models.dart';
import 'clinical_entry_form_sheet.dart';
import 'doctor_record_detail_screens.dart';
import '../../../core/data/status_catalog_store.dart';
import '../../../core/widgets/app_select_field.dart';

class DoctorClinicalScreen extends StatefulWidget {
  const DoctorClinicalScreen({super.key, this.initialPatientId, this.initialKind = ClinicalEntryKind.treatment});
  final String? initialPatientId;
  final ClinicalEntryKind initialKind;

  @override
  State<DoctorClinicalScreen> createState() => _DoctorClinicalScreenState();
}

class _DoctorClinicalScreenState extends State<DoctorClinicalScreen> {
  late ClinicalEntryKind _kind;
  String? _patientId;

  @override
  void initState() {
    super.initState();
    _patientId = widget.initialPatientId;
    _kind = widget.initialKind;
  }

  Future<void> _addEntry() async {
    final store = DoctorStore.instance;
    if (store.patients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a patient before creating clinical records.')),
      );
      return;
    }
    final entry = await ClinicalEntryFormSheet.show(
      context,
      kind: _kind,
      patients: store.patients,
      initialPatientId: _patientId,
    );
    if (entry != null) store.addClinicalEntry(entry);
  }


  Future<void> _editTemplate(DoctorPrescriptionTemplate template) async {
    final controllers = [
      TextEditingController(text: template.name),
      TextEditingController(text: template.diagnosis),
      TextEditingController(text: template.medicine),
      TextEditingController(text: template.dosage),
      TextEditingController(text: template.frequency),
      TextEditingController(text: template.duration),
      TextEditingController(text: template.instructions),
      TextEditingController(text: template.prescriber),
      TextEditingController(text: template.refills),
    ];
    final labels = ['Template name', 'Diagnosis', 'Medicine', 'Dosage', 'Frequency', 'Duration', 'Instructions', 'Prescriber', 'Refills'];
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.lg),
        child: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Edit prescription template', style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: AppSpacing.md),
            ...List.generate(controllers.length, (i) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: TextField(controller: controllers[i], maxLines: i == 6 ? 2 : 1, decoration: InputDecoration(labelText: labels[i])),
            )),
            const SizedBox(height: AppSpacing.md),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save changes'))),
          ],
        )),
      ),
    );
    if (saved == true) {
      DoctorStore.instance.updatePrescriptionTemplate(DoctorPrescriptionTemplate(
        id: template.id, name: controllers[0].text.trim(), diagnosis: controllers[1].text.trim(),
        medicine: controllers[2].text.trim(), dosage: controllers[3].text.trim(),
        frequency: controllers[4].text.trim(), duration: controllers[5].text.trim(),
        instructions: controllers[6].text.trim(), prescriber: controllers[7].text.trim(),
        refills: controllers[8].text.trim(),
      ));
    }
    for (final controller in controllers) { controller.dispose(); }
  }

  Future<void> _editEntry(DoctorClinicalEntry entry) async {
    final updated = await ClinicalEntryFormSheet.show(
      context,
      kind: entry.kind,
      patients: DoctorStore.instance.patients,
      entry: entry,
    );
    if (updated != null) DoctorStore.instance.updateClinicalEntry(updated);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([DoctorStore.instance, StatusCatalogStore.instance]),
    builder: (context, _) {
      final store = DoctorStore.instance;
      final patients = store.patients;
      final entries = store.clinicalEntries.where((e) =>
        e.kind == _kind && (_patientId == null || e.patientId == _patientId)).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      return Scaffold(
        backgroundColor: AppColors.background,
        body: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 110),
          children: [
            Text(_kind == ClinicalEntryKind.treatment ? 'Treatments' : 'Clinical care', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(_kind == ClinicalEntryKind.treatment ? 'Manage treatment plans and progress for your patients.' : 'Treatment plans, medical history and prescriptions for your patients.',
              style: TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: AppSpacing.md),
            if (patients.isNotEmpty)
              DropdownButtonFormField<String?>(
                value: _patientId,
                decoration: InputDecoration(
                  labelText: 'Filter by patient',
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border)),
                ),
                items: [
                  const DropdownMenuItem<String?>(value: null, child: Text('All patients')),
                  ...patients.map((p) => DropdownMenuItem<String?>(value: p.id, child: Text(p.name))),
                ],
                onChanged: (v) => setState(() => _patientId = v),
              ),
            const SizedBox(height: AppSpacing.md),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: ClinicalEntryKind.values.map((kind) => Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xs),
                child: ChoiceChip(
                  label: Text(kind.label),
                  selected: _kind == kind,
                  onSelected: (_) => setState(() => _kind = kind),
                  selectedColor: AppColors.primarySoft,
                  labelStyle: TextStyle(
                    color: _kind == kind ? AppColors.primary : AppColors.textMuted,
                    fontWeight: FontWeight.w800,
                  ),
                  side: BorderSide(color: _kind == kind ? AppColors.primary.withValues(alpha: .35) : AppColors.border),
                  backgroundColor: AppColors.surface,
                ),
              )).toList()),
            ),
            const SizedBox(height: AppSpacing.lg),
            SectionTitle(title: _kind.label, actionLabel: '${entries.length} entries'),
            const SizedBox(height: AppSpacing.sm),
            if (patients.isEmpty)
              const _ClinicalEmpty(
                title: 'No patients yet',
                message: 'Add a patient profile before recording clinical information.',
              )
            else if (entries.isEmpty)
              _ClinicalEmpty(
                title: 'No ${_kind.label.toLowerCase()} yet',
                message: 'Create a ${_kind.singular.toLowerCase()} for one of your patients.',
                action: 'Add ${_kind.singular.toLowerCase()}',
                onTap: _addEntry,
              )
            else
              ...entries.map((entry) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _ClinicalEntryCard(
                  entry: entry,
                  patient: store.patientById(entry.patientId),
                  onOpen: entry.kind == ClinicalEntryKind.treatment ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DoctorTreatmentDetailScreen(entryId: entry.id))) : entry.kind != ClinicalEntryKind.prescription ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DoctorClinicalEntryDetailScreen(entryId: entry.id))) : null,
                  onEdit: () => _editEntry(entry),
                  onDelete: () => store.removeClinicalEntry(entry.id),
                  onSaveTemplate: entry.kind == ClinicalEntryKind.prescription
                    ? () {
                      store.savePrescriptionTemplate(entry);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prescription template saved.')));
                    }
                    : null,
                  onDuplicate: entry.kind == ClinicalEntryKind.prescription
                    ? () => store.addClinicalEntry(entry.copyWith(
                      id: DateTime.now().microsecondsSinceEpoch.toString(),
                      date: DateTime.now(),
                    ))
                    : null,
                  onPreview: entry.kind == ClinicalEntryKind.prescription
                    ? () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => PrescriptionPreviewScreen(entry: entry, patient: store.patientById(entry.patientId)),
                    ))
                    : null,
                ),
              )),

            if (store.prescriptionTemplates.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              SectionTitle(title: 'Saved prescription templates', actionLabel: '${store.prescriptionTemplates.length}'),
              const SizedBox(height: AppSpacing.sm),
              ...store.prescriptionTemplates.map((template) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: PaworaCard(child: Row(children: [
                  const Icon(LucideIcons.bookmark, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(template.name, style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
                    Text('${template.medicine} • ${template.dosage}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                  ])),
                  AppRecordActions(onEdit: () => _editTemplate(template), onDelete: () => store.removePrescriptionTemplate(template.id)),
                ])),
              )),
            ],
            const SizedBox(height: AppSpacing.lg),
            const PaworaCard(child: Text(
              'Clinical records are local working notes. Confirm medicine, dosage and treatment decisions using your professional judgement and applicable veterinary standards.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12, height: 1.45),
            )),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _addEntry,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(LucideIcons.plus),
          label: Text('Add ${_kind.singular}'),
        ),
      );
    },
  );
}

class _ClinicalEntryCard extends StatelessWidget {
  const _ClinicalEntryCard({
    required this.entry,
    required this.patient,
    required this.onEdit,
    required this.onDelete,
    this.onOpen,
    this.onDuplicate,
    this.onPreview,
    this.onSaveTemplate,
  });
  final DoctorClinicalEntry entry;
  final DoctorPatient? patient;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onOpen;
  final VoidCallback? onDuplicate;
  final VoidCallback? onPreview;
  final VoidCallback? onSaveTemplate;

  @override
  Widget build(BuildContext context) {
    final subtitle = entry.kind == ClinicalEntryKind.prescription
      ? '${entry.medicine} • ${entry.dosage}'
      : entry.diagnosis.isNotEmpty ? entry.diagnosis : entry.kind.singular;
    return InkWell(onTap: onOpen, borderRadius: BorderRadius.circular(16), child: PaworaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 40, height: 40, decoration: const BoxDecoration(
          color: AppColors.primarySoft, shape: BoxShape.circle),
          child: Icon(_icon, color: AppColors.primary, size: 19)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(entry.title, style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
          Text(patient?.name ?? 'Patient unavailable', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
        ])),
        if (entry.kind == ClinicalEntryKind.treatment)
          _StatusLabel(StatusCatalogStore.instance.treatmentStatuses.contains(entry.status) ? entry.status : StatusCatalogStore.instance.treatmentStatuses.first),
      ]),
      const SizedBox(height: AppSpacing.sm),
      Text('Recorded ${entry.date.day}/${entry.date.month}/${entry.date.year}',
        style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
      if (entry.followUpDate != null)
        Text('Follow-up: ${entry.followUpDate!.day}/${entry.followUpDate!.month}/${entry.followUpDate!.year}',
          style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w700)),
      if (entry.kind == ClinicalEntryKind.treatment && entry.notes.isNotEmpty)
        Padding(padding: const EdgeInsets.only(top: AppSpacing.xs), child: Text('Notes: ${entry.notes}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textMuted, fontSize: 12))),
      if (entry.kind == ClinicalEntryKind.treatment && entry.milestones.isNotEmpty)
        Padding(padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: Text('Milestones: ${entry.milestones}', maxLines: 2, overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12))),
      if (entry.kind == ClinicalEntryKind.prescription) ...[
        const Divider(height: AppSpacing.lg),
        Text('${entry.frequency} • ${entry.duration}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
      ],
      const Divider(height: AppSpacing.lg),
      Wrap(spacing: 2, children: [
        if (onPreview != null)
          TextButton.icon(onPressed: onPreview, icon: const Icon(LucideIcons.fileText, size: 15), label: const Text('Preview')),
        if (onDuplicate != null)
          TextButton.icon(onPressed: onDuplicate, icon: const Icon(LucideIcons.copy, size: 15), label: const Text('Duplicate')),
        if (onSaveTemplate != null)
          TextButton.icon(onPressed: onSaveTemplate, icon: const Icon(LucideIcons.bookmark, size: 15), label: const Text('Save template')),
        if (entry.kind == ClinicalEntryKind.treatment) SizedBox(width: 175, child: AppSelectField<String>(label: 'Update status', value: StatusCatalogStore.instance.treatmentStatuses.contains(entry.status) ? entry.status : StatusCatalogStore.instance.treatmentStatuses.first, items: StatusCatalogStore.instance.treatmentStatuses, itemLabel: (value) => value, onChanged: (value) => DoctorStore.instance.updateClinicalEntry(entry.copyWith(status: value)))),
        AppRecordActions(onEdit: onEdit, onDelete: onDelete),
      ]),
    ])));
  }

  IconData get _icon => switch (entry.kind) {
    ClinicalEntryKind.treatment => LucideIcons.heartPulse,
    ClinicalEntryKind.medicalRecord => LucideIcons.fileText,
    ClinicalEntryKind.clinicalNote => LucideIcons.notebookText,
    ClinicalEntryKind.prescription => LucideIcons.fileText,
  };
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel(this.status);
  final String status;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(20)),
    child: Text(status, style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w800)),
  );
}

class _ClinicalEmpty extends StatelessWidget {
  const _ClinicalEmpty({required this.title, required this.message, this.action, this.onTap});
  final String title, message;
  final String? action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => PaworaCard(child: Column(children: [
    const Icon(LucideIcons.fileText, color: AppColors.primary, size: 30),
    const SizedBox(height: AppSpacing.sm),
    Text(title, style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w900)),
    const SizedBox(height: 4),
    Text(message, textAlign: TextAlign.center,
      style: const TextStyle(color: AppColors.textMuted, fontSize: 12, height: 1.4)),
    if (action != null) ...[
      const SizedBox(height: AppSpacing.sm),
      TextButton.icon(onPressed: onTap, icon: const Icon(LucideIcons.plus), label: Text(action!)),
    ],
  ]));
}

class PrescriptionPreviewScreen extends StatelessWidget {
  const PrescriptionPreviewScreen({super.key, required this.entry, required this.patient});
  final DoctorClinicalEntry entry;
  final DoctorPatient? patient;

  String get _date => '${entry.date.day.toString().padLeft(2, '0')}/${entry.date.month.toString().padLeft(2, '0')}/${entry.date.year}';

  pw.Document _document() {
    final doc = pw.Document();
    doc.addPage(pw.Page(
      margin: const pw.EdgeInsets.all(38),
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Center(child: pw.Text('VETERINARY PRESCRIPTION',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold))),
          pw.SizedBox(height: 8),
          pw.Divider(),
          _pdfLine('Patient', patient?.name ?? '—'),
          _pdfLine('Species', patient?.speciesLabel ?? '—'),
          _pdfLine('Guardian', patient?.ownerName ?? '—'),
          _pdfLine('Date', _date),
          _pdfLine('Diagnosis', entry.diagnosis.isEmpty ? '—' : entry.diagnosis),
          pw.SizedBox(height: 14),
          pw.Divider(),
          pw.Text(entry.medicine, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          _pdfLine('Dosage', entry.dosage),
          _pdfLine('Frequency', entry.frequency),
          _pdfLine('Duration', entry.duration.isEmpty ? '—' : entry.duration),
          _pdfLine('Instructions', entry.instructions.isEmpty ? '—' : entry.instructions),
          _pdfLine('Refills', entry.refills.isEmpty ? '—' : entry.refills),
          pw.SizedBox(height: 18),
          pw.Divider(),
          _pdfLine('Prescribed by', entry.prescriber.isEmpty ? 'Veterinarian' : entry.prescriber),
          pw.SizedBox(height: 34),
          pw.Text('Signature: ______________________________'),
        ],
      ),
    ));
    return doc;
  }

  pw.Widget _pdfLine(String label, String value) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 4),
    child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.SizedBox(width: 105, child: pw.Text(label)),
      pw.Expanded(child: pw.Text(value)),
    ]),
  );

  Future<void> _print() async {
    final bytes = await _document().save();
    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }

  Future<void> _sharePdf() async {
    final bytes = await _document().save();
    await Printing.sharePdf(bytes: bytes, filename: 'pawora-prescription-${entry.id}.pdf');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Prescription preview'),
      actions: [
        IconButton(tooltip: 'Print prescription', onPressed: _print,
          icon: const Icon(LucideIcons.printer, color: AppColors.primary)),
        IconButton(tooltip: 'Share PDF', onPressed: _sharePdf,
          icon: const Icon(LucideIcons.share2, color: AppColors.primary)),
      ],
    ),
    body: ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
      PaworaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Center(child: Icon(LucideIcons.stethoscope, size: 34, color: AppColors.primary)),
        const SizedBox(height: AppSpacing.sm),
        const Center(child: Text('VETERINARY PRESCRIPTION',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.1, color: AppColors.text))),
        const Divider(height: AppSpacing.xl),
        _line('Patient', patient?.name ?? '—'),
        _line('Species', patient?.species.label ?? '—'),
        _line('Guardian', patient?.ownerName ?? '—'),
        _line('Date', _date),
        _line('Diagnosis', entry.diagnosis.isEmpty ? '—' : entry.diagnosis),
        const Divider(height: AppSpacing.xl),
        Text(entry.medicine, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.text)),
        const SizedBox(height: AppSpacing.sm),
        _line('Dosage', entry.dosage),
        _line('Frequency', entry.frequency),
        _line('Duration', entry.duration.isEmpty ? '—' : entry.duration),
        _line('Instructions', entry.instructions.isEmpty ? '—' : entry.instructions),
        _line('Refills', entry.refills.isEmpty ? '—' : entry.refills),
        const Divider(height: AppSpacing.xl),
        _line('Prescribed by', entry.prescriber.isEmpty ? 'Veterinarian' : entry.prescriber),
        const SizedBox(height: AppSpacing.xl),
        const Text('Signature: __________________________',
          style: TextStyle(color: AppColors.textMuted)),
      ])),
      const SizedBox(height: AppSpacing.md),
      const Text('Review all patient and medicine details before printing or sharing this prescription.',
        style: TextStyle(color: AppColors.textMuted, fontSize: 12, height: 1.4)),
    ]),
  );

  Widget _line(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 105, child: Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12))),
      Expanded(child: Text(value, style: const TextStyle(color: AppColors.text, fontSize: 13, fontWeight: FontWeight.w700))),
    ]),
  );
}
