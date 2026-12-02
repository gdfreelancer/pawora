import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pawora_card.dart';
import '../../../../core/widgets/app_record_actions.dart';
import '../../pets/data/pet_store.dart';
import '../../pets/domain/pet.dart';
import '../../pets/presentation/pet_detail_screen.dart';
import '../data/health_store.dart';
import '../domain/health_models.dart';
import 'health_ui.dart';
import 'treatments_screen.dart' show showOwnerTreatmentForm;

class OwnerAppointmentDetailScreen extends StatelessWidget {
  const OwnerAppointmentDetailScreen({super.key, required this.appointmentId});
  final String appointmentId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([HealthStore.instance, PetStore.instance]),
    builder: (context, _) {
      final appointment = HealthStore.instance.appointments.where((a) => a.id == appointmentId).firstOrNull;
      if (appointment == null) return const Scaffold(body: Center(child: Text('Appointment not found')));
      final pet = PetStore.instance.pets.where((p) => p.id == appointment.petId).firstOrNull;
      final treatments = HealthStore.instance.treatments.where((t) => t.petId == appointment.petId && (t.appointmentId == appointment.id || t.appointmentId == null)).toList()
        ..sort((a,b) => b.startDate.compareTo(a.startDate));
      return Scaffold(
        appBar: AppBar(title: const Text('Appointment details')),
        body: ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
          _OwnerInfoCard(title: appointment.type, subtitle: '${_dateTime(context, appointment.dateTime)} – ${_dateTime(context, appointment.endDateTime)}', rows: [
            _OwnerInfoRow('Status', appointment.statusName ?? statusLabel(appointment.status)),
            _OwnerInfoRow('Reason / symptoms', _value(appointment.reason)),
            _OwnerInfoRow('Clinic', _value(appointment.clinic)),
            _OwnerInfoRow('Veterinarian', _value(appointment.vetName)),
            _OwnerInfoRow('Estimated fee', appointment.fee == null ? 'Not added' : appointment.fee!.toStringAsFixed(2)),
            _OwnerInfoRow('Notes', _value(appointment.notes)),
            _OwnerInfoRow('Reminder', appointment.reminderEnabled ? _reminderLabel(appointment.reminderLeadMinutes, appointment.reminderCustomAt) : 'Disabled'),
          ]),
          PaworaCard(child: SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, title: const Text('Appointment reminder', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)), subtitle: const Text('Enable or disable this local notification', style: TextStyle(fontSize: 12, color: AppColors.textMuted)), value: appointment.reminderEnabled, activeTrackColor: AppColors.primary, onChanged: (enabled) => HealthStore.instance.updateAppointment(Appointment(id: appointment.id, petId: appointment.petId, type: appointment.type, dateTime: appointment.dateTime, endDateTime: appointment.endDateTime, reason: appointment.reason, clinic: appointment.clinic, vetName: appointment.vetName, fee: appointment.fee, notes: appointment.notes, status: appointment.status, statusName: appointment.statusName, reminderEnabled: enabled, reminderLeadMinutes: appointment.reminderLeadMinutes, reminderCustomAt: appointment.reminderCustomAt)))),
          const SizedBox(height: AppSpacing.md),
          const SizedBox(height: AppSpacing.lg),
          _OwnerSection(title: 'Pet', count: pet?.name ?? 'Unavailable'),
          const SizedBox(height: AppSpacing.sm),
          if (pet == null) const Text('This pet profile is no longer available.', style: TextStyle(color: AppColors.textMuted))
          else _OwnerLinkCard(title: pet.name, subtitle: '${pet.speciesLabel} • ${pet.breed}', onTap: () => _openPet(context, pet)),
          const SizedBox(height: AppSpacing.lg),
          Row(children:[
            Expanded(child:_OwnerSection(title:'Related treatment plans',count:'${treatments.length}')),
            TextButton.icon(onPressed:()=>_addTreatmentFromAppointment(context,appointment),icon:const Icon(LucideIcons.plus,size:16),label:const Text('Add')),
          ]),
          const SizedBox(height: AppSpacing.sm),
          if (treatments.isEmpty) const Text('No treatment plans linked to this appointment yet.', style: TextStyle(color: AppColors.textMuted))
          else ...treatments.map((t) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: PaworaCard(child:Row(children:[
              Expanded(child:InkWell(onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>OwnerTreatmentDetailScreen(treatmentId:t.id))),child:Padding(padding:const EdgeInsets.symmetric(vertical:6),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text(t.name,style:const TextStyle(fontWeight:FontWeight.w800,color:AppColors.text)),
                Text('${t.dosage} • ${t.frequency}',style:const TextStyle(fontSize:12,color:AppColors.textMuted)),
              ])))),
              AppRecordActions(onEdit:()=>_editTreatmentFromAppointment(context,t),onDelete:()=>_deleteTreatmentFromAppointment(context,t)),
            ])),
          )),
        ]),
      );
    },
  );
}

class OwnerTreatmentDetailScreen extends StatelessWidget {
  const OwnerTreatmentDetailScreen({super.key, required this.treatmentId});
  final String treatmentId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([HealthStore.instance, PetStore.instance]),
    builder: (context, _) {
      final treatment = HealthStore.instance.treatments.where((t) => t.id == treatmentId).firstOrNull;
      if (treatment == null) return const Scaffold(body: Center(child: Text('Treatment plan not found')));
      final pet = PetStore.instance.pets.where((p) => p.id == treatment.petId).firstOrNull;
      final appointments = HealthStore.instance.appointments.where((a) => a.petId == treatment.petId && (treatment.appointmentId == null || a.id == treatment.appointmentId)).toList()
        ..sort((a,b) => b.dateTime.compareTo(a.dateTime));
      return Scaffold(
        appBar: AppBar(title: const Text('Treatment plan details')),
        body: ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
          _OwnerInfoCard(title: treatment.name, subtitle: '${_dateTime(context, treatment.startDate)} – ${_dateTime(context, treatment.endDate)}', rows: [
            _OwnerInfoRow('Start', _dateTime(context, treatment.startDate)),
            _OwnerInfoRow('End', _dateTime(context, treatment.endDate)),
            _OwnerInfoRow('Status', treatment.statusName ?? (treatment.status == CareStatus.active ? 'Active' : statusLabel(treatment.status))),
            _OwnerInfoRow('Dosage', _value(treatment.dosage)),
            _OwnerInfoRow('Frequency', _value(treatment.frequency)),
            _OwnerInfoRow('Diagnosis / reason', _value(treatment.diagnosis)),
            _OwnerInfoRow('Instructions', _value(treatment.instructions)),
            _OwnerInfoRow('Notes / side effects', _value(treatment.notes)),
            _OwnerInfoRow('Doses logged', '${treatment.takenDays.length}'),
            _OwnerInfoRow('Missed doses', '${treatment.missedDays.length}'),
            _OwnerInfoRow('Reminder', treatment.reminderEnabled ? _reminderLabel(treatment.reminderLeadMinutes, treatment.reminderCustomAt) : 'Disabled'),
          ]),
          PaworaCard(child: SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, title: const Text('Treatment plan reminder', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)), subtitle: const Text('Enable or disable this local notification', style: TextStyle(fontSize: 12, color: AppColors.textMuted)), value: treatment.reminderEnabled, activeTrackColor: AppColors.primary, onChanged: (enabled) => HealthStore.instance.updateTreatment(treatment.copyWith(reminderEnabled: enabled)))),
          const SizedBox(height: AppSpacing.md),
          const SizedBox(height: AppSpacing.lg),
          _OwnerSection(title: 'Pet', count: pet?.name ?? 'Unavailable'),
          const SizedBox(height: AppSpacing.sm),
          if (pet == null) const Text('This pet profile is no longer available.', style: TextStyle(color: AppColors.textMuted))
          else _OwnerLinkCard(title: pet.name, subtitle: '${pet.speciesLabel} • ${pet.breed}', onTap: () => _openPet(context, pet)),
          const SizedBox(height: AppSpacing.lg),
          _OwnerSection(title: 'Related appointments', count: '${appointments.length}'),
          const SizedBox(height: AppSpacing.sm),
          if (appointments.isEmpty) const Text('No appointments for this pet yet.', style: TextStyle(color: AppColors.textMuted))
          else ...appointments.map((a) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _OwnerLinkCard(title: a.type, subtitle: _dateTime(context, a.dateTime), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => OwnerAppointmentDetailScreen(appointmentId: a.id)))),
          )),
        ]),
      );
    },
  );
}

class _OwnerInfoCard extends StatelessWidget {
  const _OwnerInfoCard({required this.title, required this.subtitle, required this.rows});
  final String title, subtitle;
  final List<_OwnerInfoRow> rows;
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
class _OwnerInfoRow {
  const _OwnerInfoRow(this.label, this.value);
  final String label, value;
}
class _OwnerSection extends StatelessWidget {
  const _OwnerSection({required this.title, required this.count});
  final String title, count;
  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900))),
    Text(count, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
  ]);
}
class _OwnerLinkCard extends StatelessWidget {
  const _OwnerLinkCard({required this.title, required this.subtitle, required this.onTap});
  final String title, subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(16), child: PaworaCard(child: Row(children: [
    const Icon(LucideIcons.link, color: AppColors.primary), const SizedBox(width: AppSpacing.sm),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
      Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
    ])),
    const Icon(LucideIcons.chevronRight, color: AppColors.textMuted),
  ])));
}
String _value(String value) => value.trim().isEmpty ? 'Not added' : value;
String _reminderLabel(int minutes, DateTime? custom) => custom != null ? 'Enabled • ${_dateTimeLabel(custom)}' : 'Enabled • $minutes minutes before';
String _dateTimeLabel(DateTime d) => '${_date(d)} at ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
String _date(DateTime d) => '${d.day}/${d.month}/${d.year}';
String _dateTime(BuildContext context, DateTime value) => '${_date(value)} • ${TimeOfDay.fromDateTime(value).format(context)}';

void _openPet(BuildContext context, Pet pet) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => PetDetailScreen(
    pet: pet,
    onUpdated: PetStore.instance.update,
    onDeleted: () => PetStore.instance.remove(pet.id),
  )));
}

Future<void> _addTreatmentFromAppointment(BuildContext context,Appointment appointment) async {
  final value=await showOwnerTreatmentForm(context,initialPetId:appointment.petId,initialAppointmentId:appointment.id);
  if(value!=null) HealthStore.instance.addTreatment(value);
}
Future<void> _editTreatmentFromAppointment(BuildContext context,Treatment treatment) async {
  final value=await showOwnerTreatmentForm(context,existing:treatment);
  if(value!=null) HealthStore.instance.updateTreatment(value);
}
Future<void> _deleteTreatmentFromAppointment(BuildContext context,Treatment treatment) async {
  HealthStore.instance.removeTreatment(treatment.id);
}
