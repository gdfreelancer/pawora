import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pawora_card.dart';
import '../../../../core/widgets/app_record_actions.dart';
import '../domain/pet.dart';
import 'pet_form_screen.dart';
import '../../health/data/health_store.dart';
import '../../health/domain/health_models.dart';
import '../../health/presentation/health_record_detail_screens.dart';
import '../../health/presentation/appointments_screen.dart' show showOwnerAppointmentForm;
import '../../health/presentation/treatments_screen.dart' show showOwnerTreatmentForm;

class PetDetailScreen extends StatefulWidget {
  const PetDetailScreen({super.key, required this.pet, required this.onUpdated, required this.onDeleted});
  final Pet pet;
  final ValueChanged<Pet> onUpdated;
  final VoidCallback onDeleted;
  @override
  State<PetDetailScreen> createState() => _PetDetailScreenState();
}

class _PetDetailScreenState extends State<PetDetailScreen> {
  late Pet pet;
  @override
  void initState() { super.initState(); pet = widget.pet; }

  Future<void> _edit(BuildContext context) async {
    final updated = await Navigator.of(context).push<Pet>(
      MaterialPageRoute(builder: (_) => PetFormScreen(pet: pet)),
    );
    if (updated != null) { widget.onUpdated(updated); setState(() => pet = updated); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(pet.name),
      actions: [
        IconButton(onPressed: () => _edit(context), tooltip: 'Edit pet',
          icon: const Icon(LucideIcons.pencil, color: AppColors.primary)),
        IconButton(onPressed: _exportHealthReport, tooltip: 'Export health report', icon: const Icon(LucideIcons.fileText, color: AppColors.primary)),
        IconButton(onPressed: () => _confirmDelete(context), tooltip: 'Delete pet',
          icon: const Icon(LucideIcons.trash2, color: AppColors.error)),
      ],
    ),
    body: ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
      PaworaCard(child: Column(children: [
        Container(width: 132, height: 132, padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(color: AppColors.surfaceSoft, shape: BoxShape.circle),
          child: pet.imagePath == null ? SvgPicture.asset(pet.species.asset) : ClipOval(child: Image.file(File(pet.imagePath!), fit: BoxFit.cover))),
        const SizedBox(height: AppSpacing.md),
        Text(pet.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text('${pet.breed.isEmpty ? pet.speciesLabel : pet.breed} • ${pet.gender} • ${pet.status.label}',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted)),
        const SizedBox(height: AppSpacing.md),
        Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
          _InfoChip(label: pet.ageLabel),
          if (pet.weightKg != null) _InfoChip(label: '${pet.weightKg} kg'),
        ]),
      ])),
      const SizedBox(height: AppSpacing.lg),
      Text('Pet information', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
      const SizedBox(height: AppSpacing.sm),
      PaworaCard(child: Column(children: [
        _InfoRow(label: 'Species', value: pet.speciesLabel),
        _InfoRow(label: 'Breed', value: pet.breed.isEmpty ? 'Not added' : pet.breed),
        _InfoRow(label: 'Date of birth', value: pet.dateOfBirth == null ? 'Not added' : '${pet.dateOfBirth!.day}/${pet.dateOfBirth!.month}/${pet.dateOfBirth!.year}'),
        _InfoRow(label: 'Color', value: pet.color.isEmpty ? 'Not added' : pet.color),
        _InfoRow(label: 'Microchip', value: pet.microchip.isEmpty ? 'Not added' : pet.microchip),
        _InfoRow(label: 'Status', value: pet.status.label),
        _InfoRow(label: 'Allergies', value: pet.allergies.isEmpty ? 'None added' : pet.allergies),
        _InfoRow(label: 'Chronic conditions', value: pet.chronicConditions.isEmpty ? 'None added' : pet.chronicConditions),
        _InfoRow(label: 'Notes', value: pet.notes.isEmpty ? 'No notes yet' : pet.notes, last: true),
      ])),
      const SizedBox(height: AppSpacing.md),
      PaworaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Expanded(child: Text('Profile completeness', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text))), Text('${pet.profileCompleteness}%', style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.primary))]),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: pet.profileCompleteness / 100, minHeight: 7, borderRadius: BorderRadius.circular(8), backgroundColor: AppColors.surfaceSoft, color: AppColors.primary),
      ])),
      const SizedBox(height: AppSpacing.lg),
      Row(children:[
        Expanded(child:Text('Appointments',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900))),
        TextButton.icon(onPressed:()=>_addAppointment(context),icon:const Icon(LucideIcons.plus,size:17),label:const Text('Add')),
      ]),
      const SizedBox(height:AppSpacing.sm),
      ...HealthStore.instance.appointments.where((a)=>a.petId==pet.id).map((a)=>Padding(
        padding:const EdgeInsets.only(bottom:AppSpacing.sm),
        child:PaworaCard(child:Row(children:[
          Expanded(child:InkWell(onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>OwnerAppointmentDetailScreen(appointmentId:a.id))),child:Padding(padding:const EdgeInsets.symmetric(vertical:6),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(a.type,style:const TextStyle(fontWeight:FontWeight.w800,color:AppColors.text)),
            Text('${a.dateTime.day}/${a.dateTime.month}/${a.dateTime.year} • ${a.statusName??a.status.name}',style:const TextStyle(fontSize:12,color:AppColors.textMuted)),
          ])))),
          AppRecordActions(onEdit:()=>_editAppointment(context,a),onDelete:()=>_deleteAppointment(a)),
        ])),
      )),
      if(!HealthStore.instance.appointments.any((a)=>a.petId==pet.id)) const Text('No appointments yet.',style:TextStyle(color:AppColors.textMuted)),
      const SizedBox(height:AppSpacing.lg),
      Row(children:[
        Expanded(child:Text('Treatment plans',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900))),
        TextButton.icon(onPressed:()=>_addTreatment(context),icon:const Icon(LucideIcons.plus,size:17),label:const Text('Add')),
      ]),
      const SizedBox(height:AppSpacing.sm),
      ...HealthStore.instance.treatments.where((t)=>t.petId==pet.id).map((t)=>Padding(
        padding:const EdgeInsets.only(bottom:AppSpacing.sm),
        child:PaworaCard(child:Row(children:[
          Expanded(child:InkWell(onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>OwnerTreatmentDetailScreen(treatmentId:t.id))),child:Padding(padding:const EdgeInsets.symmetric(vertical:6),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(t.name,style:const TextStyle(fontWeight:FontWeight.w800,color:AppColors.text)),
            Text('${t.dosage} • ${t.frequency} • ${t.statusName??t.status.name}',style:const TextStyle(fontSize:12,color:AppColors.textMuted)),
          ])))),
          AppRecordActions(onEdit:()=>_editTreatment(context,t),onDelete:()=>_deleteTreatment(t)),
        ])),
      )),
      if(!HealthStore.instance.treatments.any((t)=>t.petId==pet.id)) const Text('No treatment plans yet.',style:TextStyle(color:AppColors.textMuted)),
    ]),
  );


  Future<void> _exportHealthReport() async {
    final appointments = HealthStore.instance.appointments.where((item) => item.petId == pet.id).toList();
    final treatments = HealthStore.instance.treatments.where((item) => item.petId == pet.id).toList();
    final vaccinations = HealthStore.instance.vaccinations.where((item) => item.petId == pet.id).toList();
    final records = HealthStore.instance.records.where((item) => item.petId == pet.id).toList();
    final weights = HealthStore.instance.weights.where((item) => item.petId == pet.id).toList();
    final vitals = HealthStore.instance.vitals.where((item) => item.petId == pet.id).toList();
    final rows = <List<String>>[
      ...appointments.map((e) => ['Appointment', _reportDate(e.dateTime), '${e.type} • ${e.reason} • ${e.statusName ?? e.status.name}']),
      ...treatments.map((e) => ['Treatment', _reportDate(e.startDate), '${e.name} • ${e.dosage} • ${e.frequency}']),
      ...vaccinations.map((e) => ['Vaccination', _reportDate(e.administeredOn), '${e.name} • next due: ${e.nextDue == null ? 'Not scheduled' : _reportDate(e.nextDue!)}']),
      ...records.map((e) => ['Medical record', _reportDate(e.date), '${e.title} • ${e.diagnosis}']),
      ...weights.map((e) => ['Weight', _reportDate(e.date), '${e.kg.toStringAsFixed(1)} kg']),
      ...vitals.map((e) => ['Observation', _reportDate(e.date), [if (e.temperatureC != null) '${e.temperatureC} °C', if (e.heartRate != null) '${e.heartRate} bpm', if (e.respiratoryRate != null) '${e.respiratoryRate} breaths/min', e.notes].where((value) => value.isNotEmpty).join(' • ')]),
    ];
    final document = pw.Document();
    document.addPage(pw.MultiPage(build: (context) => [
      pw.Header(level: 0, child: pw.Text('Pawora • ${pet.name} Health Report')),
      pw.Text('${pet.speciesLabel} • ${pet.breed} • ${pet.gender} • ${pet.ageLabel}'),
      pw.SizedBox(height: 8),
      pw.Text('Allergies: ${pet.allergies.isEmpty ? 'None recorded' : pet.allergies}'),
      pw.Text('Chronic conditions: ${pet.chronicConditions.isEmpty ? 'None recorded' : pet.chronicConditions}'),
      pw.Text('Generated: ${_reportDate(DateTime.now())}'),
      pw.SizedBox(height: 16),
      if (rows.isEmpty) pw.Text('No health records have been added for this pet yet.')
      else pw.TableHelper.fromTextArray(headers: ['Record type', 'Date', 'Details'], data: rows),
      pw.SizedBox(height: 12),
      pw.Text('This report is a summary of information entered in Pawora and is not a veterinary diagnosis.'),
    ]));
    await Printing.layoutPdf(onLayout: (_) async => document.save());
  }

  String _reportDate(DateTime value) => '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';

  Future<void> _addAppointment(BuildContext context) async {
    final value=await showOwnerAppointmentForm(context,initialPetId:pet.id);
    if(value!=null&&mounted){HealthStore.instance.addAppointment(value);setState((){});}
  }
  Future<void> _editAppointment(BuildContext context,Appointment value) async {
    final updated=await showOwnerAppointmentForm(context,existing:value);
    if(updated!=null&&mounted){HealthStore.instance.updateAppointment(updated);setState((){});}
  }
  Future<void> _deleteAppointment(Appointment value) async {
    if(!mounted)return;HealthStore.instance.removeAppointment(value.id);setState((){});
  }
  Future<void> _addTreatment(BuildContext context) async {
    final value=await showOwnerTreatmentForm(context,initialPetId:pet.id);
    if(value!=null&&mounted){HealthStore.instance.addTreatment(value);setState((){});}
  }
  Future<void> _editTreatment(BuildContext context,Treatment value) async {
    final updated=await showOwnerTreatmentForm(context,existing:value);
    if(updated!=null&&mounted){HealthStore.instance.updateTreatment(updated);setState((){});}
  }
  Future<void> _deleteTreatment(Treatment value) async {
    if(!mounted)return;HealthStore.instance.removeTreatment(value.id);setState((){});
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await AppDeleteConfirmation.show(
      context,
      title: 'Delete pet profile?',
      message: 'This will remove ${pet.name} and all locally stored records linked to this pet.',
    );
    if (confirmed && context.mounted) {
      widget.onDeleted();
      Navigator.pop(context);
    }
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: AppColors.secondarySoft, borderRadius: BorderRadius.circular(30)),
    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      child: Text(label, style: const TextStyle(color: AppColors.text, fontSize: 12, fontWeight: FontWeight.w800))),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.last = false});
  final String label, value;
  final bool last;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 13))),
      const SizedBox(width: 12),
      Expanded(child: Text(value, textAlign: TextAlign.end,
        style: const TextStyle(color: AppColors.text, fontSize: 13, fontWeight: FontWeight.w700))),
    ]),
  );
}
