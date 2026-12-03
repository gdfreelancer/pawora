import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_select_field.dart';
import '../../../core/widgets/pawora_card.dart';
import '../../doctor/data/doctor_store.dart';
import '../../doctor/domain/doctor_models.dart';
import '../../doctor/domain/clinical_models.dart';
import '../../doctor/domain/practice_models.dart';
import '../../owner/pets/data/pet_store.dart';
import '../../owner/pets/domain/pet.dart';
import '../../owner/health/data/health_store.dart';
import '../../owner/daily_care/data/daily_care_store.dart';
import '../../owner/expenses/data/pet_expense_store.dart';
import '../../owner/profile/data/owner_profile_store.dart';

class HealthAnalyticsScreen extends StatefulWidget {
  const HealthAnalyticsScreen({super.key, required this.isDoctor});
  final bool isDoctor;

  @override
  State<HealthAnalyticsScreen> createState() => _HealthAnalyticsScreenState();
}

class _HealthAnalyticsScreenState extends State<HealthAnalyticsScreen> {
  String _period = 'Last 30 days';
  String? _petId;

  static const _periods = ['Last 7 days', 'Last 30 days', 'Last 90 days', 'Last year', 'All time'];

  DateTime? get _from {
    final now = DateTime.now();
    return switch (_period) {
      'Last 7 days' => DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6)),
      'Last 30 days' => DateTime(now.year, now.month, now.day).subtract(const Duration(days: 29)),
      'Last 90 days' => DateTime(now.year, now.month, now.day).subtract(const Duration(days: 89)),
      'Last year' => DateTime(now.year - 1, now.month, now.day),
      _ => null,
    };
  }

  bool _inRange(DateTime date) {
    final from = _from;
    return from == null || (!date.isBefore(from) && !date.isAfter(DateTime.now().add(const Duration(days: 1))));
  }

  bool _forPet(String? id) => _petId == null || id == _petId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.isDoctor ? DoctorStore.instance : Listenable.merge([
      PetStore.instance, HealthStore.instance, DailyCareStore.instance, PetExpenseStore.instance, OwnerProfileStore.instance,
    ]),
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: Text(widget.isDoctor ? 'Practice analytics' : 'Health analytics'),
        actions: [
          IconButton(
            tooltip: 'Export PDF report',
            onPressed: _exportReport,
            icon: const Icon(LucideIcons.fileDown),
          ),
        ],
      ),
      body: widget.isDoctor ? _doctorBody() : _ownerBody(),
    ),
  );

  Widget _filters({required List<Pet> pets}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppSelectField<String>(
        label: 'Report period',
        value: _period,
        items: _periods,
        itemLabel: (value) => value,
        onChanged: (value) => setState(() => _period = value),
      ),
      if (!widget.isDoctor && pets.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.sm),
        AppSelectField<String?>(
          label: 'Pet',
          value: _petId,
          items: [null, ...pets.map((pet) => pet.id)],
          itemLabel: (id) => id == null ? 'All pets' : pets.firstWhere((pet) => pet.id == id).name,
          onChanged: (value) => setState(() => _petId = value),
        ),
      ],
    ],
  );

  Widget _ownerBody() {
    final pets = PetStore.instance.pets;
    final health = HealthStore.instance;
    final care = DailyCareStore.instance;
    final expenses = PetExpenseStore.instance.expenses.where((e) => _inRange(e.date) && _forPet(e.petId)).toList();
    final appointments = health.appointments.where((e) => _inRange(e.dateTime) && _forPet(e.petId)).toList();
    final treatments = health.treatments.where((e) => _forPet(e.petId) && !_isBeforeEnd(e.endDate)).toList();
    final weights = health.weights.where((e) => _inRange(e.date) && _forPet(e.petId)).toList()..sort((a,b)=>a.date.compareTo(b.date));
    final vitals = health.vitals.where((e) => _inRange(e.date) && _forPet(e.petId)).toList();
    final vaccines = health.vaccinations.where((e) => _inRange(e.administeredOn) && _forPet(e.petId)).toList();
    final records = health.records.where((e) => _inRange(e.date) && _forPet(e.petId)).toList();
    final activities = care.activities.where((e) => _inRange(e.dateTime) && _forPet(e.petId)).toList();
    final meals = care.meals.where((e) => _inRange(e.dateTime) && _forPet(e.petId)).toList();
    final grooming = care.grooming.where((e) => _inRange(e.date) && _forPet(e.petId)).toList();
    final totalSpend = expenses.fold<double>(0, (sum,e)=>sum+e.amount);
    final weightValues = weights.map((e)=>e.kg).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 100), children: [
      const Text('A clear picture of your pet’s wellbeing and care history.', style: TextStyle(color: AppColors.textMuted)),
      const SizedBox(height: AppSpacing.md),
      _filters(pets: pets),
      const SizedBox(height: AppSpacing.md),
      if (pets.isEmpty)
        const PaworaCard(child: Text('Add a pet to start viewing health analytics.', style: TextStyle(color: AppColors.textMuted)))
      else ...[
        _sectionTitle('Health overview'),
        _metricGrid([
          _MetricData('Appointments', '${appointments.length}', LucideIcons.calendarCheck),
          _MetricData('Treatments', '${treatments.length}', LucideIcons.pill),
          _MetricData('Vaccinations', '${vaccines.length}', LucideIcons.shieldCheck),
          _MetricData('Health records', '${records.length + vitals.length}', LucideIcons.fileHeart),
        ]),
        const SizedBox(height: AppSpacing.lg),
        _sectionTitle('Weight progress'),
        PaworaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(weights.isEmpty ? 'No weight entries in this period' : '${weights.last.kg.toStringAsFixed(1)} kg latest recorded weight',
            style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
          if (weights.length > 1) ...[
            const SizedBox(height: 4),
            Text('${(weights.last.kg - weights.first.kg) >= 0 ? '+' : ''}${(weights.last.kg - weights.first.kg).toStringAsFixed(1)} kg over ${weights.length} records',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ],
          const SizedBox(height: AppSpacing.md),
          _MiniBarChart(values: weightValues, labels: weights.map((e)=>'${e.date.day}/${e.date.month}').toList(), suffix: ' kg'),
        ])),
        const SizedBox(height: AppSpacing.lg),
        _sectionTitle('Daily care'),
        _metricGrid([
          _MetricData('Activities', '${activities.length}', LucideIcons.activity),
          _MetricData('Meals logged', '${meals.length}', LucideIcons.utensils),
          _MetricData('Grooming', '${grooming.length}', LucideIcons.scissors),
          _MetricData('Vitals', '${vitals.length}', LucideIcons.heartPulse),
        ]),
        const SizedBox(height: AppSpacing.lg),
        _sectionTitle('Pet expenses'),
        PaworaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${OwnerProfileStore.instance.currencySymbol}${totalSpend.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.text)),
          const Text('Total recorded expenses in selected period', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          const SizedBox(height: AppSpacing.md),
          if (expenses.isEmpty) const Text('No expenses recorded for this period.', style: TextStyle(color: AppColors.textMuted))
          else ..._categoryRows(expenses.map((e)=>(e.category,e.amount)).toList()),
        ])),
        const SizedBox(height: AppSpacing.lg),
        _sectionTitle('Recent health activity'),
        if (appointments.isEmpty && vaccines.isEmpty && records.isEmpty)
          const PaworaCard(child: Text('No health activity recorded for this period.', style: TextStyle(color: AppColors.textMuted)))
        else ...[
          ...appointments.take(4).map((e)=>_ActivityRow(icon:LucideIcons.calendarDays,title:e.type,subtitle:'Appointment • ${_date(e.dateTime)}')),
          ...vaccines.take(3).map((e)=>_ActivityRow(icon:LucideIcons.shieldCheck,title:e.name,subtitle:'Vaccination • ${_date(e.administeredOn)}')),
          ...records.take(3).map((e)=>_ActivityRow(icon:LucideIcons.fileText,title:e.title,subtitle:'${e.type} • ${_date(e.date)}')),
        ],
      ],
      const SizedBox(height: AppSpacing.md),
      _reportNote(),
    ]);
  }

  bool _isBeforeEnd(DateTime end) => end.isBefore(DateTime.now().subtract(const Duration(days: 1)));

  Widget _doctorBody() {
    final store = DoctorStore.instance;
    final appointments = store.appointments.where((e)=>_inRange(e.dateTime)).toList();
    final completed = appointments.where((e)=>e.status == DoctorAppointmentStatus.completed).length;
    final treatments = store.clinicalEntries.where((e)=>e.kind == ClinicalEntryKind.treatment && _inRange(e.date)).toList();
    final clinical = store.clinicalEntries.where((e)=>_inRange(e.date)).toList();
    final practice = store.practiceRecords.where((e)=>_inRange(e.date)).toList();
    final invoices = practice.where((e)=>e.kind == PracticeRecordKind.invoice).toList();
    final billed = invoices.fold<double>(0,(sum,e)=>sum+e.amount);
    final paid = invoices.where((e)=>e.status.toLowerCase().contains('paid')).fold<double>(0,(sum,e)=>sum+e.amount);
    final upcoming = appointments.where((e)=>e.dateTime.isAfter(DateTime.now()) && ![DoctorAppointmentStatus.cancelled,DoctorAppointmentStatus.noShow].contains(e.status)).length;
    return ListView(padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 100), children: [
      const Text('A practice-wide view of visits, clinical work and billing.', style: TextStyle(color: AppColors.textMuted)),
      const SizedBox(height: AppSpacing.md),
      _filters(pets: const []),
      const SizedBox(height: AppSpacing.md),
      _sectionTitle('Practice overview'),
      _metricGrid([
        _MetricData('Patients', '${store.patients.length}', LucideIcons.pawPrint),
        _MetricData('Appointments', '${appointments.length}', LucideIcons.calendarCheck),
        _MetricData('Completed visits', '$completed', LucideIcons.checkCircle),
        _MetricData('Upcoming visits', '$upcoming', LucideIcons.calendarClock),
      ]),
      const SizedBox(height: AppSpacing.lg),
      _sectionTitle('Clinical activity'),
      _metricGrid([
        _MetricData('Treatment plans', '${treatments.length}', LucideIcons.pill),
        _MetricData('Clinical records', '${clinical.length}', LucideIcons.fileText),
        _MetricData('Vaccinations', '${practice.where((e)=>e.kind==PracticeRecordKind.vaccination).length}', LucideIcons.shieldCheck),
        _MetricData('Lab records', '${practice.where((e)=>e.kind==PracticeRecordKind.laboratory).length}', LucideIcons.testTube),
      ]),
      const SizedBox(height: AppSpacing.lg),
      _sectionTitle('Billing summary'),
      PaworaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('₹${billed.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.text)),
        const Text('Total invoiced', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
        const SizedBox(height: AppSpacing.md),
        Row(children: [
          Expanded(child: _BillingValue(label:'Paid',value:paid,color:AppColors.success)),
          const SizedBox(width:AppSpacing.sm),
          Expanded(child: _BillingValue(label:'Outstanding',value:(billed-paid).clamp(0,double.infinity),color:AppColors.warning)),
        ]),
        const SizedBox(height: AppSpacing.md),
        Text('${invoices.length} invoices • ${practice.where((e)=>e.kind==PracticeRecordKind.preventive).length} preventive care records',
          style: const TextStyle(fontSize: 12,color:AppColors.textMuted)),
      ])),
      const SizedBox(height: AppSpacing.lg),
      _sectionTitle('Appointment status'),
      PaworaCard(child: Column(children: DoctorAppointmentStatus.values.map((status) {
        final count = appointments.where((e)=>e.status==status).length;
        return _ProgressRow(label:status.label,value:count,total:appointments.length);
      }).toList())),
      const SizedBox(height: AppSpacing.lg),
      _sectionTitle('Recent clinical activity'),
      if (clinical.isEmpty && practice.isEmpty)
        const PaworaCard(child: Text('No clinical or healthcare records in this period.', style: TextStyle(color: AppColors.textMuted)))
      else ...[
        ...clinical.take(5).map((e)=>_ActivityRow(icon:LucideIcons.fileText,title:e.title,subtitle:'${e.kind.singular} • ${_date(e.date)}')),
        ...practice.take(5).map((e)=>_ActivityRow(icon:LucideIcons.activity,title:e.title,subtitle:'${e.kind.label} • ${_date(e.date)}')),
      ],
      const SizedBox(height: AppSpacing.md),
      _reportNote(),
    ]);
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.text)),
  );

  Widget _metricGrid(List<_MetricData> items) => GridView.count(
    crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
    childAspectRatio: 2.45, crossAxisSpacing: AppSpacing.sm, mainAxisSpacing: AppSpacing.sm,
    children: items.map((item)=>PaworaCard(padding:const EdgeInsets.symmetric(horizontal:12,vertical:10),child:Row(children:[
      Container(width:34,height:34,decoration:const BoxDecoration(color:AppColors.primarySoft,shape:BoxShape.circle),child:Icon(item.icon,color:AppColors.primary,size:17)),
      const SizedBox(width:AppSpacing.sm),
      Expanded(child:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(item.value,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:AppColors.text)),
        Text(item.label,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:10,color:AppColors.textMuted)),
      ])),
    ]))).toList(),
  );

  Widget _categoryRows(List<(String,double)> entries) {
    final totals=<String,double>{};
    for(final entry in entries){totals[entry.$1]=(totals[entry.$1]??0)+entry.$2;}
    final sorted=totals.entries.toList()..sort((a,b)=>b.value.compareTo(a.value));
    return Column(children:sorted.take(5).map((e)=>Padding(
      padding:const EdgeInsets.only(bottom:8),
      child:Row(children:[
        Expanded(child:Text(e.key,style:const TextStyle(fontSize:12,color:AppColors.text))),
        Text('₹${e.value.toStringAsFixed(0)}',style:const TextStyle(fontSize:12,fontWeight:FontWeight.w800,color:AppColors.text)),
      ]),
    )).toList());
  }

  Widget _reportNote() => const Text(
    'Analytics are calculated from records currently saved in this app on this device. Missing or unrecorded information is not included. These summaries are informational and are not a veterinary diagnosis.',
    style: TextStyle(fontSize:11,color:AppColors.textMuted,height:1.4),
  );

  Future<void> _exportReport() async {
    final doc = pw.Document();
    final generated = DateTime.now();
    final lines = <List<String>>[];
    if (widget.isDoctor) {
      final store=DoctorStore.instance;
      final visits=store.appointments.where((e)=>_inRange(e.dateTime)).toList();
      final clinical=store.clinicalEntries.where((e)=>_inRange(e.date)).toList();
      final practice=store.practiceRecords.where((e)=>_inRange(e.date)).toList();
      final invoices=practice.where((e)=>e.kind==PracticeRecordKind.invoice).toList();
      lines.addAll([
        ['Patients','${store.patients.length}'],
        ['Appointments','${visits.length}'],
        ['Completed visits','${visits.where((e)=>e.status==DoctorAppointmentStatus.completed).length}'],
        ['Treatment plans','${clinical.where((e)=>e.kind==ClinicalEntryKind.treatment).length}'],
        ['Clinical records','${clinical.length}'],
        ['Healthcare records','${practice.length}'],
        ['Invoices total','₹${invoices.fold<double>(0,(s,e)=>s+e.amount).toStringAsFixed(2)}'],
      ]);
    } else {
      final health=HealthStore.instance;
      final care=DailyCareStore.instance;
      final expense=PetExpenseStore.instance.expenses.where((e)=>_inRange(e.date)&&_forPet(e.petId)).toList();
      lines.addAll([
        ['Pets','${PetStore.instance.pets.where((p)=>_petId==null||p.id==_petId).length}'],
        ['Appointments','${health.appointments.where((e)=>_inRange(e.dateTime)&&_forPet(e.petId)).length}'],
        ['Treatment plans','${health.treatments.where((e)=>_forPet(e.petId)).length}'],
        ['Weight records','${health.weights.where((e)=>_inRange(e.date)&&_forPet(e.petId)).length}'],
        ['Vaccinations','${health.vaccinations.where((e)=>_inRange(e.administeredOn)&&_forPet(e.petId)).length}'],
        ['Meals logged','${care.meals.where((e)=>_inRange(e.dateTime)&&_forPet(e.petId)).length}'],
        ['Activities','${care.activities.where((e)=>_inRange(e.dateTime)&&_forPet(e.petId)).length}'],
        ['Expenses total','${OwnerProfileStore.instance.currencySymbol}${expense.fold<double>(0,(s,e)=>s+e.amount).toStringAsFixed(2)}'],
      ]);
    }
    doc.addPage(pw.MultiPage(
      pageFormat:PdfPageFormat.a4,
      build:(context)=>[
        pw.Text(widget.isDoctor?'Pawora • Practice report':'Pawora • Pet health report',style:pw.TextStyle(fontSize:22,fontWeight:pw.FontWeight.bold)),
        pw.SizedBox(height:6),
        pw.Text('Period: $_period'),
        pw.Text('Generated: ${_date(generated)}'),
        pw.SizedBox(height:18),
        pw.Table.fromTextArray(
          headers:const ['Metric','Value'],
          data:lines,
          headerStyle:pw.TextStyle(fontWeight:pw.FontWeight.bold,color:PdfColors.white),
          headerDecoration:const pw.BoxDecoration(color:PdfColor.fromInt(0xFFE99561)),
          cellStyle:const pw.TextStyle(fontSize:10),
          cellPadding:const pw.EdgeInsets.all(8),
        ),
        pw.SizedBox(height:16),
        pw.Text('This report reflects information entered in Pawora on this device. It may not include care or transactions that were not recorded.'),
      ],
    ));
    await Printing.layoutPdf(onLayout:(format)=>doc.save(),name:widget.isDoctor?'pawora-practice-report.pdf':'pawora-health-report.pdf');
  }

  static String _date(DateTime date)=>'${date.day.toString().padLeft(2,'0')}/${date.month.toString().padLeft(2,'0')}/${date.year}';
}

class _MetricData {
  const _MetricData(this.label,this.value,this.icon);
  final String label,value;
  final IconData icon;
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.icon,required this.title,required this.subtitle});
  final IconData icon;
  final String title,subtitle;
  @override
  Widget build(BuildContext context)=>Padding(
    padding:const EdgeInsets.only(bottom:AppSpacing.xs),
    child:PaworaCard(child:Row(children:[
      Container(width:36,height:36,decoration:const BoxDecoration(color:AppColors.primarySoft,shape:BoxShape.circle),child:Icon(icon,color:AppColors.primary,size:17)),
      const SizedBox(width:AppSpacing.sm),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(title,style:const TextStyle(fontWeight:FontWeight.w800,color:AppColors.text)),
        Text(subtitle,style:const TextStyle(fontSize:11,color:AppColors.textMuted)),
      ])),
    ])),
  );
}

class _BillingValue extends StatelessWidget {
  const _BillingValue({required this.label,required this.value,required this.color});
  final String label;
  final double value;
  final Color color;
  @override
  Widget build(BuildContext context)=>Container(
    padding:const EdgeInsets.all(10),
    decoration:BoxDecoration(color:color.withValues(alpha:.12),borderRadius:BorderRadius.circular(12)),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(label,style:TextStyle(fontSize:11,color:color,fontWeight:FontWeight.w800)),
      const SizedBox(height:3),
      Text('₹${value.toStringAsFixed(0)}',style:const TextStyle(fontWeight:FontWeight.w900,color:AppColors.text)),
    ]),
  );
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({required this.label,required this.value,required this.total});
  final String label;
  final int value,total;
  @override
  Widget build(BuildContext context)=>Padding(
    padding:const EdgeInsets.symmetric(vertical:6),
    child:Row(children:[
      SizedBox(width:92,child:Text(label,style:const TextStyle(fontSize:11,color:AppColors.textMuted))),
      Expanded(child:ClipRRect(borderRadius:BorderRadius.circular(8),child:LinearProgressIndicator(
        minHeight:7,value:total==0?0:value/total,backgroundColor:AppColors.surfaceSoft,color:AppColors.primary,
      ))),
      const SizedBox(width:8),
      SizedBox(width:22,child:Text('$value',textAlign:TextAlign.end,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w800,color:AppColors.text))),
    ]),
  );
}

class _MiniBarChart extends StatelessWidget {
  const _MiniBarChart({required this.values,required this.labels,this.suffix=''});
  final List<double> values;
  final List<String> labels;
  final String suffix;
  @override
  Widget build(BuildContext context) {
    if(values.isEmpty)return const SizedBox(height:45,child:Center(child:Text('Add records to see a trend.',style:TextStyle(color:AppColors.textMuted,fontSize:12))));
    final shown=values.length>8?values.sublist(values.length-8):values;
    final shownLabels=labels.length>8?labels.sublist(labels.length-8):labels;
    final maxValue=shown.fold<double>(0,(m,v)=>v>m?v:m);
    return SizedBox(height:126,child:Row(
      crossAxisAlignment:CrossAxisAlignment.end,
      children:List.generate(shown.length,(i){
        final v=shown[i];
        final h=maxValue<=0?4:(v/maxValue*74).clamp(4,74).toDouble();
        return Expanded(child:Padding(
          padding:const EdgeInsets.symmetric(horizontal:3),
          child:Column(mainAxisAlignment:MainAxisAlignment.end,children:[
            Text('${v.toStringAsFixed(1)}',style:const TextStyle(fontSize:9,color:AppColors.textMuted)),
            const SizedBox(height:4),
            Container(height:h,decoration:BoxDecoration(color:AppColors.primary,borderRadius:BorderRadius.circular(6))),
            const SizedBox(height:5),
            Text(i<shownLabels.length?shownLabels[i]:'',maxLines:1,overflow:TextOverflow.clip,style:const TextStyle(fontSize:8,color:AppColors.textMuted)),
          ]),
        ));
      }),
    ));
  }
}
