import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/primary_button.dart';
import '../domain/clinical_models.dart';
import '../data/doctor_store.dart';
import '../domain/doctor_models.dart';

class ClinicalEntryFormSheet extends StatefulWidget {
  const ClinicalEntryFormSheet({
    super.key,
    required this.kind,
    required this.patients,
    this.entry,
    this.initialPatientId,
  });
  final ClinicalEntryKind kind;
  final List<DoctorPatient> patients;
  final DoctorClinicalEntry? entry;
  final String? initialPatientId;

  static Future<DoctorClinicalEntry?> show(
    BuildContext context, {
    required ClinicalEntryKind kind,
    required List<DoctorPatient> patients,
    DoctorClinicalEntry? entry,
    String? initialPatientId,
  }) => AppBottomSheet.show<DoctorClinicalEntry>(
    context: context,
    builder: (_) => ClinicalEntryFormSheet(
      kind: kind,
      patients: patients,
      entry: entry,
      initialPatientId: initialPatientId,
    ),
  );

  @override
  State<ClinicalEntryFormSheet> createState() => _ClinicalEntryFormSheetState();
}

class _ClinicalEntryFormSheetState extends State<ClinicalEntryFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late String _patientId;
  late DateTime _date;
  DateTime? _followUp;
  late String _status;
  String? _templateId;
  late final TextEditingController _title;
  late final TextEditingController _diagnosis;
  late final TextEditingController _symptoms;
  late final TextEditingController _medicine;
  late final TextEditingController _dosage;
  late final TextEditingController _frequency;
  late final TextEditingController _duration;
  late final TextEditingController _instructions;
  late final TextEditingController _sideEffects;
  late final TextEditingController _milestones;
  late final TextEditingController _findings;
  late final TextEditingController _plan;
  late final TextEditingController _attachment;
  late final TextEditingController _prescriber;
  late final TextEditingController _refills;

  bool get _isTreatment => widget.kind == ClinicalEntryKind.treatment;
  bool get _isRecord => widget.kind == ClinicalEntryKind.medicalRecord;
  bool get _isNote => widget.kind == ClinicalEntryKind.clinicalNote;
  bool get _isPrescription => widget.kind == ClinicalEntryKind.prescription;

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    _patientId = e?.patientId ?? widget.initialPatientId ?? widget.patients.first.id;
    _date = e?.date ?? DateTime.now();
    _followUp = e?.followUpDate;
    _status = e?.status ?? 'Active';
    _title = TextEditingController(text: e?.title ?? '');
    _diagnosis = TextEditingController(text: e?.diagnosis ?? '');
    _symptoms = TextEditingController(text: e?.symptoms ?? '');
    _medicine = TextEditingController(text: e?.medicine ?? '');
    _dosage = TextEditingController(text: e?.dosage ?? '');
    _frequency = TextEditingController(text: e?.frequency ?? '');
    _duration = TextEditingController(text: e?.duration ?? '');
    _instructions = TextEditingController(text: e?.instructions ?? '');
    _sideEffects = TextEditingController(text: e?.sideEffects ?? '');
    _milestones = TextEditingController(text: e?.milestones ?? '');
    _findings = TextEditingController(text: e?.findings ?? '');
    _plan = TextEditingController(text: e?.plan ?? '');
    _attachment = TextEditingController(text: e?.attachmentReference ?? '');
    _prescriber = TextEditingController(text: e?.prescriber ?? '');
    _refills = TextEditingController(text: e?.refills ?? '');
  }

  @override
  void dispose() {
    for (final c in [_title, _diagnosis, _symptoms, _medicine, _dosage, _frequency,
      _duration, _instructions, _sideEffects, _milestones, _findings, _plan,
      _attachment, _prescriber, _refills]) {
      c.dispose();
    }
    super.dispose();
  }

  InputDecoration _dec(String label) => InputDecoration(
    labelText: label,
    filled: true,
    fillColor: AppColors.surfaceSoft,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
  );

  Widget _field(TextEditingController controller, String label, {
    int lines = 1, bool required = false, TextInputType? keyboard,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: TextFormField(
      controller: controller,
      maxLines: lines,
      keyboardType: keyboard,
      decoration: _dec(label),
      validator: required ? (v) => v == null || v.trim().isEmpty ? 'Required' : null : null,
    ),
  );

  Future<void> _pickDate({required bool followUp}) async {
    final now = DateTime.now();
    final initial = followUp ? (_followUp ?? _date) : _date;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 15),
    );
    if (picked != null) setState(() {
      if (followUp) {
        _followUp = picked;
      } else {
        _date = picked;
      }
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final old = widget.entry;
    Navigator.pop(context, DoctorClinicalEntry(
      id: old?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      patientId: _patientId,
      kind: widget.kind,
      title: _title.text.trim(),
      date: _date,
      diagnosis: _diagnosis.text.trim(),
      symptoms: _symptoms.text.trim(),
      medicine: _medicine.text.trim(),
      dosage: _dosage.text.trim(),
      frequency: _frequency.text.trim(),
      duration: _duration.text.trim(),
      instructions: _instructions.text.trim(),
      sideEffects: _sideEffects.text.trim(),
      milestones: _milestones.text.trim(),
      followUpDate: _followUp,
      findings: _findings.text.trim(),
      plan: _plan.text.trim(),
      attachmentReference: _attachment.text.trim(),
      prescriber: _prescriber.text.trim(),
      refills: _refills.text.trim(),
      status: _status,
    ));
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg,
      MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg),
    child: Form(
      key: _formKey,
      child: SingleChildScrollView(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(
            color: AppColors.border, borderRadius: BorderRadius.circular(9)))),
          const SizedBox(height: AppSpacing.md),
          Text(widget.entry == null ? 'Add ${widget.kind.singular}' : 'Edit ${widget.kind.singular}',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            value: _patientId,
            decoration: _dec('Patient'),
            items: widget.patients.map((p) => DropdownMenuItem(
              value: p.id, child: Text('${p.name} • ${p.ownerName}'))).toList(),
            onChanged: (v) { if (v != null) setState(() => _patientId = v); },
          ),
          const SizedBox(height: AppSpacing.sm),
          _field(_title, _isPrescription ? 'Prescription title / diagnosis' : 'Title', required: true),
          if (_isRecord || _isNote || _isTreatment || _isPrescription)
            _field(_diagnosis, 'Diagnosis'),
          if (_isRecord || _isNote)
            _field(_symptoms, 'Presenting symptoms', lines: 2),
          if (_isPrescription && DoctorStore.instance.prescriptionTemplates.isNotEmpty) ...[
            DropdownButtonFormField<String?>(
              value: _templateId,
              decoration: _dec('Use saved prescription template'),
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('Start from scratch')),
                ...DoctorStore.instance.prescriptionTemplates.map((t) =>
                  DropdownMenuItem<String?>(value: t.id, child: Text(t.name))),
              ],
              onChanged: (id) {
                if (id == null) {
                  setState(() => _templateId = null);
                  return;
                }
                final template = DoctorStore.instance.prescriptionTemplates.firstWhere((t) => t.id == id);
                setState(() {
                  _templateId = id;
                  _title.text = template.name;
                  _diagnosis.text = template.diagnosis;
                  _medicine.text = template.medicine;
                  _dosage.text = template.dosage;
                  _frequency.text = template.frequency;
                  _duration.text = template.duration;
                  _instructions.text = template.instructions;
                  _prescriber.text = template.prescriber;
                  _refills.text = template.refills;
                });
              },
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (_isTreatment || _isPrescription) ...[
            _field(_medicine, 'Medicine / treatment name', required: true),
            _field(_dosage, 'Dosage', required: true),
            _field(_frequency, 'Frequency', required: true),
            _field(_duration, 'Duration'),
            _field(_instructions, 'Administration instructions', lines: 2),
          ],
          if (_isTreatment) ...[
            _field(_sideEffects, 'Possible / observed side effects', lines: 2),
            _field(_milestones, 'Treatment milestones and progress', lines: 3),
            DropdownButtonFormField<String>(
              value: _status,
              decoration: _dec('Treatment status'),
              items: const ['Active', 'On hold', 'Completed', 'Discontinued']
                .map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) { if (v != null) setState(() => _status = v); },
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (_isRecord) ...[
            _field(_findings, 'Examination findings / results', lines: 3),
            _field(_plan, 'Treatment / care provided', lines: 2),
            _field(_attachment, 'Attachment reference (optional)'),
          ],
          if (_isNote) ...[
            _field(_findings, 'Clinical findings', lines: 3),
            _field(_plan, 'Assessment and plan', lines: 3),
            _field(_attachment, 'Attachment reference (optional)'),
          ],
          if (_isPrescription) ...[
            _field(_prescriber, 'Prescribed by'),
            _field(_refills, 'Refills (if applicable)'),
          ],
          OutlinedButton.icon(
            onPressed: () => _pickDate(followUp: false),
            icon: const Icon(LucideIcons.calendarDays, size: 18),
            label: Text('Record date: ${_date.day}/${_date.month}/${_date.year}'),
          ),
          if (_isTreatment || _isNote) ...[
            const SizedBox(height: AppSpacing.xs),
            OutlinedButton.icon(
              onPressed: () => _pickDate(followUp: true),
              icon: const Icon(LucideIcons.calendarClock, size: 18),
              label: Text(_followUp == null
                ? 'Add follow-up date'
                : 'Follow-up: ${_followUp!.day}/${_followUp!.month}/${_followUp!.year}'),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: widget.entry == null ? 'Save entry' : 'Save changes',
            leading: const Icon(LucideIcons.check, size: 18),
            onPressed: _save,
          ),
        ],
      )),
    ),
  );
}
