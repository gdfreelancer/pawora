import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_select_field.dart';
import '../../../../core/widgets/pawora_card.dart';
import '../../pets/data/pet_store.dart';
import '../../health/data/health_store.dart';
import '../domain/health_models.dart';

class OwnerHealthTimelineScreen extends StatefulWidget {
  const OwnerHealthTimelineScreen({super.key});
  @override
  State<OwnerHealthTimelineScreen> createState() => _OwnerHealthTimelineScreenState();
}

class _OwnerHealthTimelineScreenState extends State<OwnerHealthTimelineScreen> {
  String _petId = 'all';
  String _kind = 'All activity';

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([PetStore.instance, HealthStore.instance]),
    builder: (context, _) {
      final pets = PetStore.instance.pets;
      final store = HealthStore.instance;
      final events = <_TimelineEvent>[
        ...store.appointments.map((e) => _TimelineEvent(e.dateTime, 'Appointment', e.type, e.reason, e.petId, LucideIcons.calendarDays, e.statusName ?? e.status.name)),
        ...store.treatments.map((e) => _TimelineEvent(e.startDate, 'Treatment', e.name, '${e.dosage} • ${e.frequency}', e.petId, LucideIcons.pill, e.statusName ?? e.status.name)),
        ...store.vaccinations.map((e) => _TimelineEvent(e.administeredOn, 'Vaccination', e.name, e.nextDue == null ? 'No next dose scheduled' : 'Next due ${_date(e.nextDue!)}', e.petId, LucideIcons.syringe, 'Administered')),
        ...store.records.map((e) => _TimelineEvent(e.date, 'Medical record', e.title, e.diagnosis.isEmpty ? e.type : e.diagnosis, e.petId, LucideIcons.fileHeart, e.type)),
        ...store.weights.map((e) => _TimelineEvent(e.date, 'Weight', '${e.kg.toStringAsFixed(1)} kg', e.note, e.petId, LucideIcons.scale, 'Measurement')),
        ...store.vitals.map((e) => _TimelineEvent(e.date, 'Observation', 'Health observation', [if(e.temperatureC!=null) '${e.temperatureC} °C', if(e.heartRate!=null) '${e.heartRate} bpm', if(e.respiratoryRate!=null) '${e.respiratoryRate} breaths/min'].join(' • '), e.petId, LucideIcons.activity, 'Recorded')),
      ];
      final filtered = events.where((e) => (_petId == 'all' || e.petId == _petId) && (_kind == 'All activity' || e.kind == _kind)).toList()..sort((a,b)=>b.date.compareTo(a.date));
      final kinds = ['All activity', 'Appointment', 'Treatment', 'Vaccination', 'Medical record', 'Weight', 'Observation'];
      return Scaffold(
        appBar: AppBar(title: const Text('Health timeline')),
        body: pets.isEmpty ? const Center(child: Text('Add a pet to view its health timeline.')) : ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            AppSelectField<String>(label: 'Pet', value: _petId, items: ['all', ...pets.map((p)=>p.id)], itemLabel: (id)=>id=='all'?'All pets':pets.firstWhere((p)=>p.id==id).name, onChanged: (v)=>setState(()=>_petId=v)),
            const SizedBox(height: AppSpacing.sm),
            AppSelectField<String>(label: 'Activity type', value: _kind, items: kinds, itemLabel: (v)=>v, onChanged: (v)=>setState(()=>_kind=v)),
            const SizedBox(height: AppSpacing.md),
            Row(children: [Expanded(child: Text('Health history', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900))), Text('${filtered.length} events', style: const TextStyle(color: AppColors.textMuted, fontSize: 12))]),
            const SizedBox(height: AppSpacing.sm),
            if (filtered.isEmpty) const PaworaCard(child: Text('No health activity matches these filters.', style: TextStyle(color: AppColors.textMuted))),
            ...filtered.map((event) {
              final pet = pets.where((p)=>p.id==event.petId).firstOrNull;
              return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: PaworaCard(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(width: 40, height: 40, decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle), child: Icon(event.icon, color: AppColors.primary, size: 19)),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(event.title, style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
                  Text('${pet?.name ?? 'Pet'} • ${event.kind} • ${_date(event.date)}', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                  if (event.description.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(event.description, style: const TextStyle(fontSize: 12, color: AppColors.text))),
                  Padding(padding: const EdgeInsets.only(top: 4), child: Text(event.status, style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w800))),
                ])),
              ])));
            }),
          ],
        ),
      );
    },
  );

  String _date(DateTime value) => '${value.day.toString().padLeft(2,'0')}/${value.month.toString().padLeft(2,'0')}/${value.year}';
}

class _TimelineEvent {
  const _TimelineEvent(this.date, this.kind, this.title, this.description, this.petId, this.icon, this.status);
  final DateTime date;
  final String kind, title, description, petId, status;
  final IconData icon;
}
