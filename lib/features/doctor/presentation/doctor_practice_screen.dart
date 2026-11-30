import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/pawora_card.dart';
import '../../../core/widgets/section_title.dart';
import '../data/doctor_store.dart';
import '../domain/doctor_models.dart';
import '../domain/practice_models.dart';

class DoctorPracticeScreen extends StatefulWidget {
  const DoctorPracticeScreen({super.key, this.initialSection = 0});

  final int initialSection;

  @override
  State<DoctorPracticeScreen> createState() => _DoctorPracticeScreenState();
}

class _DoctorPracticeScreenState extends State<DoctorPracticeScreen> {
  int _section = 0;

  @override
  void initState() {
    super.initState();
    _section = widget.initialSection.clamp(0, 5).toInt();
  }
  static const _sections = ['Vitals', 'Vaccines', 'Laboratory', 'Preventive', 'Billing', 'Practice'];
  PracticeRecordKind get _kind => switch (_section) {
    0 => PracticeRecordKind.vital, 1 => PracticeRecordKind.vaccination,
    2 => PracticeRecordKind.laboratory, 3 => PracticeRecordKind.preventive,
    _ => PracticeRecordKind.invoice,
  };

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DoctorStore.instance,
    builder: (context, _) {
      final store = DoctorStore.instance;
      final profile = store.practiceProfile;
      if (_section == 5) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Doctor & clinic profile'),
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 100),
            children: [
          _header(context),
          _profileCard(profile),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(onPressed: _editProfile, icon: const Icon(LucideIcons.pencil), label: const Text('Edit practice profile')),
          const SizedBox(height: AppSpacing.md),
          const PaworaCard(child: Text('Add your professional details, clinic contact information, opening hours, services and fee guide. These details stay on this device.', style: TextStyle(color: AppColors.textMuted, height: 1.45))),
            ],
          ),
        );
      }
      final records = store.practiceRecords.where((r) => r.kind == _kind).toList()
        ..sort((a,b) => b.date.compareTo(a.date));
      final total = records.where((r) => r.kind == PracticeRecordKind.invoice).fold<double>(0,(s,r)=>s+r.amount);
      final unpaid = records.where((r) => r.kind == PracticeRecordKind.invoice && r.status != 'Paid').fold<double>(0,(s,r)=>s+r.amount);
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Healthcare & practice'),
          backgroundColor: AppColors.background,
          surfaceTintColor: Colors.transparent,
        ),
        body: ListView(padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 110), children: [
          _header(context),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: List.generate(_sections.length, (i) => Padding(
            padding: const EdgeInsets.only(right: 7),
            child: ChoiceChip(label: Text(_sections[i]), selected: _section == i,
              onSelected: (_) => setState(() => _section = i),
              selectedColor: AppColors.primarySoft, backgroundColor: AppColors.surface,
              side: BorderSide(color: _section == i ? AppColors.primary : AppColors.border)),
          )))),
          const SizedBox(height: AppSpacing.md),
          if (_section == 4) ...[
            Row(children: [
              Expanded(child: _summary('Invoiced', total)),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: _summary('Outstanding', unpaid)),
            ]),
            const SizedBox(height: AppSpacing.md),
          ],
          SectionTitle(title: _sections[_section], actionLabel: '${records.length} records'),
          const SizedBox(height: AppSpacing.sm),
          if (records.isEmpty)
            PaworaCard(child: Column(children: [
              Icon(_section == 4 ? LucideIcons.receipt : LucideIcons.heartPulse, color: AppColors.primary, size: 30),
              const SizedBox(height: AppSpacing.sm),
              Text('No ${_sections[_section].toLowerCase()} recorded', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
              const SizedBox(height: 4),
              const Text('Add a record to keep this patient information organised.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ]))
          else ...records.map((r) => Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: _recordCard(r))),
          const SizedBox(height: AppSpacing.md),
          const PaworaCard(child: Text('Use this workspace for clinical record keeping. Enter measured values and laboratory reference ranges from validated veterinary sources; this app does not interpret results or provide diagnoses.', style: TextStyle(color: AppColors.textMuted, fontSize: 12, height: 1.45))),
        ]),
        floatingActionButton: FloatingActionButton.extended(onPressed: _addRecord,
          backgroundColor: AppColors.primary, foregroundColor: Colors.white,
          icon: const Icon(LucideIcons.plus), label: Text(_section == 4 ? 'Create invoice' : 'Add record')),
      );
    },
  );

  Widget _header(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: AppSpacing.md), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('Healthcare & practice', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
    const SizedBox(height: 4),
    const Text('Vitals, preventive care and everyday clinic operations.', style: TextStyle(color: AppColors.textMuted)),
  ]));

  Widget _summary(String label, double value) => PaworaCard(padding: const EdgeInsets.all(AppSpacing.md), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
    const SizedBox(height: 5),
    Text('₹${value.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w900, fontSize: 19)),
  ]));

  Widget _recordCard(DoctorPracticeRecord record) {
    final store = DoctorStore.instance;
    final patient = store.patientById(record.patientId);
    return PaworaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(record.title, style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
          Text(patient?.name ?? 'Patient unavailable', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        ])),
        Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: record.status == 'Paid' ? AppColors.secondarySoft : AppColors.primarySoft, borderRadius: BorderRadius.circular(20)),
          child: Text(record.status, style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w800))),
      ]),
      if (record.result.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 7), child: Text(record.result, style: const TextStyle(color: AppColors.text, fontSize: 13))),
      if (record.detail.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(record.detail, style: const TextStyle(color: AppColors.textMuted, fontSize: 12))),
      if (record.kind == PracticeRecordKind.invoice) Padding(padding: const EdgeInsets.only(top: 5), child: Text('Amount: ₹${record.amount.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w800))),
      Text('Date: ${record.date.day}/${record.date.month}/${record.date.year}${record.dueDate == null ? '' : ' • Due: ${record.dueDate!.day}/${record.dueDate!.month}/${record.dueDate!.year}'}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
      const Divider(height: AppSpacing.lg),
      Wrap(spacing: 4, children: [
        if (record.kind == PracticeRecordKind.invoice && record.status != 'Paid')
          TextButton.icon(onPressed: () => store.updatePracticeRecord(record.copyWith(status: 'Paid')), icon: const Icon(LucideIcons.check, size: 15), label: const Text('Mark paid')),
        if (record.kind == PracticeRecordKind.invoice && record.status == 'Paid')
          TextButton.icon(onPressed: () => store.updatePracticeRecord(record.copyWith(status: 'Unpaid')), icon: const Icon(LucideIcons.undo2, size: 15), label: const Text('Mark unpaid')),
        TextButton.icon(onPressed: () => _editRecord(record), icon: const Icon(LucideIcons.pencil, size: 15), label: const Text('Edit')),
        TextButton.icon(onPressed: () => store.removePracticeRecord(record.id), style: TextButton.styleFrom(foregroundColor: AppColors.error), icon: const Icon(LucideIcons.trash2, size: 15), label: const Text('Delete')),
      ]),
    ]));
  }

  Widget _profileCard(DoctorPracticeProfile p) => PaworaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [const CircleAvatar(backgroundColor: AppColors.primarySoft, child: Icon(LucideIcons.stethoscope, color: AppColors.primary)), const SizedBox(width: AppSpacing.sm), Expanded(child: Text(p.clinicName.isEmpty ? 'Your clinic' : p.clinicName, style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text, fontSize: 17)))]),
    const Divider(height: AppSpacing.lg),
    _profileLine('Veterinarian', p.doctorName), _profileLine('Phone', p.phone), _profileLine('Email', p.email),
    _profileLine('Address', p.address), _profileLine('Opening hours', p.hours),
    _profileLine('Services', p.services), _profileLine('Fee guide', p.fees),
  ]));

  Widget _profileLine(String label, String value) => Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    SizedBox(width: 105, child: Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12))),
    Expanded(child: Text(value.isEmpty ? 'Not added' : value, style: const TextStyle(color: AppColors.text, fontSize: 13, fontWeight: FontWeight.w700))),
  ]));

  Future<void> _addRecord() async {
    final store = DoctorStore.instance;
    if (store.patients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add a patient before recording this information.')));
      return;
    }
    await _recordSheet();
  }
  Future<void> _editRecord(DoctorPracticeRecord record) => _recordSheet(record: record);

  Future<void> _recordSheet({DoctorPracticeRecord? record}) async {
    final store = DoctorStore.instance;
    final title = TextEditingController(text: record?.title ?? '');
    final detail = TextEditingController(text: record?.detail ?? '');
    final result = TextEditingController(text: record?.result ?? '');
    final amount = TextEditingController(text: record?.amount == 0 ? '' : record!.amount.toString());
    String patientId = record?.patientId ?? store.patients.first.id;
    final kind = record?.kind ?? _kind;
    final isInvoice = kind == PracticeRecordKind.invoice;
    String status = isInvoice ? (record?.status == 'Paid' ? 'Paid' : 'Unpaid') : (record?.status ?? 'Recorded');
    DateTime date = record?.date ?? DateTime.now();
    DateTime? due = record?.dueDate;
    final saved = await showModalBottomSheet<bool>(context: context, isScrollControlled: true, backgroundColor: AppColors.surface, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg),
      child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(5)))),
        const SizedBox(height: AppSpacing.md),
        Text(record == null ? 'Add ${kind.label.toLowerCase()}' : 'Edit ${kind.label.toLowerCase()}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.text)),
        const SizedBox(height: AppSpacing.md),
        DropdownButtonFormField<String>(value: patientId, decoration: const InputDecoration(labelText: 'Patient'), items: store.patients.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(), onChanged: (v) => refresh(() => patientId = v ?? patientId)),
        const SizedBox(height: 10),
        TextField(controller: title, decoration: InputDecoration(labelText: isInvoice ? 'Invoice title / service' : kind == PracticeRecordKind.vital ? 'Measurement (e.g. Weight, Temperature)' : kind == PracticeRecordKind.vaccination ? 'Vaccine name' : kind == PracticeRecordKind.laboratory ? 'Test name' : 'Preventive care item')),
        const SizedBox(height: 10),
        TextField(controller: result, decoration: InputDecoration(labelText: isInvoice ? 'Invoice number / reference' : kind == PracticeRecordKind.laboratory ? 'Result and reference range' : kind == PracticeRecordKind.vital ? 'Measured value and unit' : 'Dose / outcome / status'), maxLines: 2),
        const SizedBox(height: 10),
        TextField(controller: detail, decoration: const InputDecoration(labelText: 'Notes / instructions', alignLabelWithHint: true), maxLines: 2),
        if (isInvoice) ...[
          const SizedBox(height: 10), TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Amount (INR)', prefixText: '₹ ')),
          const SizedBox(height: 10), DropdownButtonFormField<String>(value: status == 'Paid' ? 'Paid' : 'Unpaid', decoration: const InputDecoration(labelText: 'Payment status'), items: const [DropdownMenuItem(value: 'Unpaid', child: Text('Unpaid')), DropdownMenuItem(value: 'Paid', child: Text('Paid'))], onChanged: (v) => refresh(() => status = v ?? 'Unpaid')),
        ] else if (kind == PracticeRecordKind.preventive || kind == PracticeRecordKind.vaccination) ...[
          const SizedBox(height: 10), DropdownButtonFormField<String>(value: status, decoration: const InputDecoration(labelText: 'Status'), items: const ['Scheduled','Completed','Due','Overdue'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => refresh(() => status = v ?? status)),
        ],
        const SizedBox(height: AppSpacing.md),
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: () async { final d = await showDatePicker(context: ctx, initialDate: date, firstDate: DateTime(2000), lastDate: DateTime(2100)); if (d != null) refresh(() => date = d); }, icon: const Icon(LucideIcons.calendar), label: Text('${date.day}/${date.month}/${date.year}'))),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: OutlinedButton.icon(onPressed: () async { final d = await showDatePicker(context: ctx, initialDate: due ?? date, firstDate: DateTime(2000), lastDate: DateTime(2100)); if (d != null) refresh(() => due = d); }, icon: const Icon(LucideIcons.calendarClock), label: Text(due == null ? 'Next due date' : '${due!.day}/${due!.month}/${due!.year}'))),
        ]),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save record'))),
      ])),
    )));
    if (saved == true && title.text.trim().isNotEmpty) {
      final parsed = double.tryParse(amount.text.trim()) ?? 0;
      final item = DoctorPracticeRecord(id: record?.id ?? DateTime.now().microsecondsSinceEpoch.toString(), patientId: patientId, kind: kind, title: title.text.trim(), date: date, detail: detail.text.trim(), result: result.text.trim(), status: status, amount: parsed, dueDate: due);
      if (record == null) store.addPracticeRecord(item); else store.updatePracticeRecord(item);
    }
    title.dispose(); detail.dispose(); result.dispose(); amount.dispose();
  }

  Future<void> _editProfile() async {
    final p = DoctorStore.instance.practiceProfile;
    final controllers = [p.doctorName,p.clinicName,p.phone,p.email,p.address,p.hours,p.services,p.fees].map((value) => TextEditingController(text: value)).toList();
    const labels = ['Veterinarian name','Clinic name','Phone','Email','Clinic address','Opening hours','Services offered','Consultation / service fees'];
    final saved = await showModalBottomSheet<bool>(context: context, isScrollControlled: true, backgroundColor: AppColors.surface, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg),
      child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Practice details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.text)),
        ...List.generate(controllers.length, (i) => Padding(padding: const EdgeInsets.only(top: 10), child: TextField(controller: controllers[i], maxLines: i == 4 || i == 5 || i == 6 || i == 7 ? 2 : 1, decoration: InputDecoration(labelText: labels[i])))),
        const SizedBox(height: AppSpacing.md),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save practice details'))),
      ])),
    ));
    if (saved == true) DoctorStore.instance.updatePracticeProfile(DoctorPracticeProfile(
      doctorName:controllers[0].text, clinicName:controllers[1].text, phone:controllers[2].text,
      email:controllers[3].text, address:controllers[4].text, hours:controllers[5].text,
      services:controllers[6].text, fees:controllers[7].text,
    ));
    for (final c in controllers) { c.dispose(); }
  }
}
