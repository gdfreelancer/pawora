import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/pawora_card.dart';
import '../../../core/widgets/section_title.dart';
import '../data/doctor_store.dart';
import '../domain/doctor_models.dart';
import '../domain/doctor_reminder.dart';

class DoctorToolsScreen extends StatefulWidget {
  const DoctorToolsScreen({super.key});
  @override
  State<DoctorToolsScreen> createState() => _DoctorToolsScreenState();
}

class _DoctorToolsScreenState extends State<DoctorToolsScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DoctorStore.instance,
    builder: (context, _) {
      final store = DoctorStore.instance;
      final reminders = [...store.reminders]..sort((a,b) => a.dueAt.compareTo(b.dueAt));
      final pending = reminders.where((r) => !r.isCompleted).toList();
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Reminders & reports'),
          backgroundColor: AppColors.background,
          surfaceTintColor: Colors.transparent,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 100),
          children: [
        Text('Doctor tools', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        const Text('Reminders, follow-ups and practice reports.', style: TextStyle(color: AppColors.textMuted)),
        const SizedBox(height: AppSpacing.md),
        SegmentedButton<int>(segments: const [
          ButtonSegment(value: 0, label: Text('Reminders'), icon: Icon(LucideIcons.bell)),
          ButtonSegment(value: 1, label: Text('Reports'), icon: Icon(LucideIcons.chartNoAxesCombined)),
        ], selected: {_tab}, onSelectionChanged: (v) => setState(() => _tab = v.first)),
        const SizedBox(height: AppSpacing.md),
        if (_tab == 0) ...[
          Row(children: [
            Expanded(child: _countCard('Pending', pending.length, LucideIcons.bellRing)),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: _countCard('Completed', reminders.length - pending.length, LucideIcons.circleCheck)),
          ]),
          const SizedBox(height: AppSpacing.md),
          SectionTitle(title: 'Reminder list', actionLabel: '${reminders.length} total'),
          const SizedBox(height: AppSpacing.sm),
          if (reminders.isEmpty)
            const PaworaCard(child: Text('No reminders yet. Add follow-ups, vaccination due dates, payment reminders or general tasks.', style: TextStyle(color: AppColors.textMuted, height: 1.4)))
          else ...reminders.map((r) => Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: _reminderCard(r))),
          Align(alignment: Alignment.center, child: FilledButton.icon(onPressed: _addReminder, icon: const Icon(LucideIcons.plus), label: const Text('Add reminder'))),
        ] else ...[
          _reportSummary(),
          const SizedBox(height: AppSpacing.md),
          const SectionTitle(title: 'Practice overview'),
          const SizedBox(height: AppSpacing.sm),
          _reportLine('Registered patients', store.patients.length.toString()),
          _reportLine('Scheduled appointments', store.appointments.where((a) => a.status == DoctorAppointmentStatus.scheduled).length.toString()),
          _reportLine('Completed appointments', store.appointments.where((a) => a.status == DoctorAppointmentStatus.completed).length.toString()),
          _reportLine('Clinical entries', store.clinicalEntries.length.toString()),
          _reportLine('Vaccination records', store.practiceRecords.where((r) => r.kind.name == 'vaccination').length.toString()),
          _reportLine('Laboratory records', store.practiceRecords.where((r) => r.kind.name == 'laboratory').length.toString()),
          _reportLine('Invoices recorded', store.practiceRecords.where((r) => r.kind.name == 'invoice').length.toString()),
          _reportLine('Total invoiced', '₹${store.practiceRecords.where((r) => r.kind.name == 'invoice').fold<double>(0,(s,r)=>s+r.amount).toStringAsFixed(2)}'),
          _reportLine('Outstanding', '₹${store.practiceRecords.where((r) => r.kind.name == 'invoice' && r.status != 'Paid').fold<double>(0,(s,r)=>s+r.amount).toStringAsFixed(2)}'),
          const SizedBox(height: AppSpacing.md),
          SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: _exportReport, icon: const Icon(LucideIcons.fileDown), label: const Text('Export practice report PDF'))),
          const SizedBox(height: AppSpacing.sm),
          const Text('Report figures are calculated from records currently held in this app. They are not audited accounting statements.', style: TextStyle(color: AppColors.textMuted, fontSize: 11, height: 1.4)),
        ],
          ],
        ),
      );
    },
  );

  Widget _countCard(String label, int count, IconData icon) => PaworaCard(padding: const EdgeInsets.all(AppSpacing.md), child: Row(children: [
    Icon(icon, color: AppColors.primary, size: 22), const SizedBox(width: AppSpacing.sm),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$count', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: AppColors.text)),
      Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
    ])),
  ]));

  Widget _reminderCard(DoctorReminder r) {
    final patient = r.patientId == null ? null : DoctorStore.instance.patientById(r.patientId!);
    final overdue = !r.isCompleted && r.dueAt.isBefore(DateTime.now());
    return PaworaCard(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 38, height: 38, decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle), child: Icon(r.isCompleted ? LucideIcons.check : LucideIcons.bell, color: AppColors.primary, size: 18)),
      const SizedBox(width: AppSpacing.sm),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(r.title, style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
        Text('${r.category.label}${patient == null ? '' : ' • ${patient.name}'}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
        Text('${r.dueAt.day}/${r.dueAt.month}/${r.dueAt.year} • ${TimeOfDay.fromDateTime(r.dueAt).format(context)}', style: TextStyle(color: overdue ? AppColors.error : AppColors.textMuted, fontSize: 11, fontWeight: overdue ? FontWeight.w800 : FontWeight.normal)),
        if (r.notes.isNotEmpty) Text(r.notes, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        Wrap(spacing: 2, children: [
          TextButton(onPressed: () => DoctorStore.instance.updateReminder(r.copyWith(isCompleted: !r.isCompleted)), child: Text(r.isCompleted ? 'Reopen' : 'Complete')),
          TextButton(onPressed: () => _editReminder(r), child: const Text('Edit')),
          TextButton(onPressed: () => DoctorStore.instance.removeReminder(r.id), style: TextButton.styleFrom(foregroundColor: AppColors.error), child: const Text('Delete')),
        ]),
      ])),
    ]));
  }

  Widget _reportSummary() {
    final store = DoctorStore.instance;
    final invoiceTotal = store.practiceRecords.where((r) => r.kind.name == 'invoice').fold<double>(0,(s,r)=>s+r.amount);
    final paid = store.practiceRecords.where((r) => r.kind.name == 'invoice' && r.status == 'Paid').fold<double>(0,(s,r)=>s+r.amount);
    return PaworaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Practice snapshot', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
      const SizedBox(height: AppSpacing.sm),
      Row(children: [
        Expanded(child: _miniMetric('Patients', store.patients.length.toString())),
        Expanded(child: _miniMetric('Appointments', store.appointments.length.toString())),
        Expanded(child: _miniMetric('Paid', '₹${paid.toStringAsFixed(0)}')),
      ]),
      const SizedBox(height: 5),
      Text('Generated ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year} • Total billed ₹${invoiceTotal.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
    ]));
  }

  Widget _miniMetric(String label, String value) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(value, style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w900, fontSize: 16)),
    Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
  ]);

  Widget _reportLine(String label, String value) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [
    Expanded(child: Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12))),
    Text(value, style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w800, fontSize: 12)),
  ]));

  Future<void> _addReminder() => _reminderSheet();
  Future<void> _editReminder(DoctorReminder r) => _reminderSheet(reminder: r);

  Future<void> _reminderSheet({DoctorReminder? reminder}) async {
    final store = DoctorStore.instance;
    final title = TextEditingController(text: reminder?.title ?? '');
    final notes = TextEditingController(text: reminder?.notes ?? '');
    DateTime due = reminder?.dueAt ?? DateTime.now().add(const Duration(days: 1));
    DoctorReminderCategory category = reminder?.category ?? DoctorReminderCategory.general;
    String? patientId = reminder?.patientId;
    final saved = await showModalBottomSheet<bool>(context: context, isScrollControlled: true, backgroundColor: AppColors.surface, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg),
      child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(reminder == null ? 'New reminder' : 'Edit reminder', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.text)),
        const SizedBox(height: AppSpacing.md),
        TextField(controller: title, decoration: const InputDecoration(labelText: 'Reminder title')),
        const SizedBox(height: 10),
        DropdownButtonFormField<DoctorReminderCategory>(value: category, decoration: const InputDecoration(labelText: 'Category'), items: DoctorReminderCategory.values.map((v) => DropdownMenuItem(value: v, child: Text(v.label))).toList(), onChanged: (v) => refresh(() => category = v ?? category)),
        const SizedBox(height: 10),
        DropdownButtonFormField<String?>(value: patientId, decoration: const InputDecoration(labelText: 'Related patient (optional)'), items: [
          const DropdownMenuItem<String?>(value: null, child: Text('No patient')),
          ...store.patients.map((p) => DropdownMenuItem<String?>(value: p.id, child: Text(p.name))),
        ], onChanged: (v) => refresh(() => patientId = v)),
        const SizedBox(height: 10),
        TextField(controller: notes, maxLines: 2, decoration: const InputDecoration(labelText: 'Notes')),
        const SizedBox(height: AppSpacing.md),
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: () async { final d = await showDatePicker(context: ctx, initialDate: due, firstDate: DateTime(2000), lastDate: DateTime(2100)); if (d != null) refresh(() => due = DateTime(d.year,d.month,d.day,due.hour,due.minute)); }, icon: const Icon(LucideIcons.calendar), label: Text('${due.day}/${due.month}/${due.year}'))),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: OutlinedButton.icon(onPressed: () async { final t = await showTimePicker(context: ctx, initialTime: TimeOfDay.fromDateTime(due)); if (t != null) refresh(() => due = DateTime(due.year,due.month,due.day,t.hour,t.minute)); }, icon: const Icon(LucideIcons.clock), label: Text(TimeOfDay.fromDateTime(due).format(ctx)))),
        ]),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save reminder'))),
      ])),
    )));
    if (saved == true && title.text.trim().isNotEmpty) {
      final item = DoctorReminder(id: reminder?.id ?? DateTime.now().microsecondsSinceEpoch.toString(), title: title.text.trim(), dueAt: due, category: category, patientId: patientId, notes: notes.text.trim(), isCompleted: reminder?.isCompleted ?? false);
      if (reminder == null) store.addReminder(item); else store.updateReminder(item);
    }
    title.dispose(); notes.dispose();
  }

  Future<void> _exportReport() async {
    final store = DoctorStore.instance;
    final doc = pw.Document();
    final profile = store.practiceProfile;
    final invoices = store.practiceRecords.where((r) => r.kind.name == 'invoice').toList();
    final total = invoices.fold<double>(0,(s,r)=>s+r.amount);
    final outstanding = invoices.where((r)=>r.status!='Paid').fold<double>(0,(s,r)=>s+r.amount);
    doc.addPage(pw.MultiPage(build: (context) => [
      pw.Text(profile.clinicName.isEmpty ? 'Pawora – Practice report' : profile.clinicName, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 5),
      pw.Text('Generated on ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}'),
      pw.Divider(),
      pw.Header(level: 1, child: pw.Text('Practice overview')),
      _pdfRow('Veterinarian', profile.doctorName),
      _pdfRow('Patients', store.patients.length.toString()),
      _pdfRow('Appointments', store.appointments.length.toString()),
      _pdfRow('Scheduled appointments', store.appointments.where((a)=>a.status==DoctorAppointmentStatus.scheduled).length.toString()),
      _pdfRow('Completed appointments', store.appointments.where((a)=>a.status==DoctorAppointmentStatus.completed).length.toString()),
      _pdfRow('Clinical records', store.clinicalEntries.length.toString()),
      _pdfRow('Vaccination records', store.practiceRecords.where((r)=>r.kind.name=='vaccination').length.toString()),
      _pdfRow('Lab records', store.practiceRecords.where((r)=>r.kind.name=='laboratory').length.toString()),
      pw.Header(level: 1, child: pw.Text('Billing summary')),
      _pdfRow('Invoices', invoices.length.toString()),
      _pdfRow('Total invoiced', 'INR ${total.toStringAsFixed(2)}'),
      _pdfRow('Outstanding', 'INR ${outstanding.toStringAsFixed(2)}'),
      pw.SizedBox(height: 12),
      pw.Text('This report is generated from local app records and is not an audited financial statement.', style: const pw.TextStyle(fontSize: 9)),
    ]));
    final bytes = await doc.save();
    await Printing.sharePdf(bytes: bytes, filename: 'pawora-practice-report.pdf');
  }

  pw.Widget _pdfRow(String label, String value) => pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 4), child: pw.Row(children: [
    pw.SizedBox(width: 180, child: pw.Text(label)),
    pw.Expanded(child: pw.Text(value.isEmpty ? '—' : value)),
  ]));
}
