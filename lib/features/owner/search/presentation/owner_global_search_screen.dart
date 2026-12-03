import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pawora_card.dart';
import '../../pets/data/pet_store.dart';
import '../../pets/domain/pet.dart';
import '../../pets/presentation/pet_detail_screen.dart';
import '../../health/data/health_store.dart';
import '../../health/presentation/health_record_detail_screens.dart';

class OwnerGlobalSearchScreen extends StatefulWidget {
  const OwnerGlobalSearchScreen({super.key});
  @override
  State<OwnerGlobalSearchScreen> createState() => _OwnerGlobalSearchScreenState();
}

class _OwnerGlobalSearchScreenState extends State<OwnerGlobalSearchScreen> {
  final _query = TextEditingController();
  String _filter = 'All';

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([PetStore.instance, HealthStore.instance]),
    builder: (context, _) {
      final query = _query.text.trim().toLowerCase();
      final pets = PetStore.instance.pets;
      final health = HealthStore.instance;
      final results = <_SearchResult>[];

      if (_filter == 'All' || _filter == 'Pets') {
        for (final pet in pets) {
          final matches = [pet.name, pet.speciesLabel, pet.breed, pet.microchip, pet.allergies, pet.chronicConditions]
              .any((value) => value.toLowerCase().contains(query));
          if (query.isEmpty || matches) {
            results.add(_SearchResult(
              kind: 'Pet',
              title: pet.name,
              subtitle: '${pet.speciesLabel} • ${pet.breed} • ${pet.status.label}',
              icon: LucideIcons.pawPrint,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PetDetailScreen(
                pet: pet,
                onUpdated: PetStore.instance.update,
                onDeleted: () => PetStore.instance.remove(pet.id),
              ))),
            ));
          }
        }
      }

      if (_filter == 'All' || _filter == 'Appointments') {
        for (final appointment in health.appointments) {
          final petName = pets.where((pet) => pet.id == appointment.petId).firstOrNull?.name ?? 'Pet';
          final values = [appointment.type, appointment.reason, appointment.clinic, appointment.vetName, petName];
          if (query.isEmpty || values.any((value) => value.toLowerCase().contains(query))) {
            results.add(_SearchResult(
              kind: 'Appointment',
              title: appointment.type,
              subtitle: '$petName • ${_date(appointment.dateTime)}',
              icon: LucideIcons.calendarDays,
              onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => OwnerAppointmentDetailScreen(appointmentId: appointment.id),
              )),
            ));
          }
        }
      }

      if (_filter == 'All' || _filter == 'Treatments') {
        for (final treatment in health.treatments) {
          final petName = pets.where((pet) => pet.id == treatment.petId).firstOrNull?.name ?? 'Pet';
          final values = [treatment.name, treatment.diagnosis, treatment.dosage, treatment.instructions, petName];
          if (query.isEmpty || values.any((value) => value.toLowerCase().contains(query))) {
            results.add(_SearchResult(
              kind: 'Treatment',
              title: treatment.name,
              subtitle: '$petName • ${treatment.dosage} • ${treatment.frequency}',
              icon: LucideIcons.pill,
              onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => OwnerTreatmentDetailScreen(treatmentId: treatment.id),
              )),
            ));
          }
        }
      }

      if (_filter == 'All' || _filter == 'Vaccinations') {
        for (final vaccine in health.vaccinations) {
          final petName = pets.where((pet) => pet.id == vaccine.petId).firstOrNull?.name ?? 'Pet';
          final values = [vaccine.name, vaccine.veterinarian, petName];
          if (query.isEmpty || values.any((value) => value.toLowerCase().contains(query))) {
            results.add(_SearchResult(
              kind: 'Vaccination',
              title: vaccine.name,
              subtitle: '$petName • ${_date(vaccine.administeredOn)}',
              icon: LucideIcons.syringe,
            ));
          }
        }
      }

      if (_filter == 'All' || _filter == 'Medical records') {
        for (final record in health.records) {
          final petName = pets.where((pet) => pet.id == record.petId).firstOrNull?.name ?? 'Pet';
          final values = [record.title, record.type, record.diagnosis, record.symptoms, record.treatment, record.veterinarian, petName];
          if (query.isEmpty || values.any((value) => value.toLowerCase().contains(query))) {
            results.add(_SearchResult(
              kind: 'Medical record',
              title: record.title,
              subtitle: '$petName • ${_date(record.date)}',
              icon: LucideIcons.fileHeart,
            ));
          }
        }
      }

      results.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      const filters = ['All', 'Pets', 'Appointments', 'Treatments', 'Vaccinations', 'Medical records'];
      return Scaffold(
        appBar: AppBar(title: const Text('Search Pawora')),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
            child: TextField(
              controller: _query,
              onChanged: (_) => setState(() {}),
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: const Icon(LucideIcons.search, color: AppColors.primary),
                hintText: 'Search pets, clinics, medicines, records...',
                suffixIcon: _query.text.isEmpty ? null : IconButton(
                  onPressed: () { _query.clear(); setState(() {}); },
                  icon: const Icon(LucideIcons.x),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              children: filters.map((filter) => Padding(
                padding: const EdgeInsets.only(right: 7),
                child: ChoiceChip(
                  label: Text(filter),
                  selected: _filter == filter,
                  onSelected: (_) => setState(() => _filter = filter),
                  showCheckmark: false,
                  selectedColor: AppColors.primarySoft,
                  side: BorderSide(color: _filter == filter ? AppColors.primary : AppColors.border),
                ),
              )).toList(),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? Center(child: Text(
                    query.isEmpty ? 'Start typing to search your pet care records.' : 'No matching records found.',
                    style: const TextStyle(color: AppColors.textMuted),
                  ))
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: results.length,
                    separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final result = results[index];
                      return InkWell(
                        onTap: result.onTap,
                        borderRadius: BorderRadius.circular(16),
                        child: PaworaCard(child: Row(children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
                            child: Icon(result.icon, color: AppColors.primary),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(result.title, style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
                            Text('${result.kind} • ${result.subtitle}', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                          ])),
                          const Icon(LucideIcons.chevronRight, color: AppColors.textMuted),
                        ])),
                      );
                    },
                  ),
          ),
        ]),
      );
    },
  );

  String _date(DateTime date) => '${date.day}/${date.month}/${date.year}';
}

class _SearchResult {
  const _SearchResult({required this.kind, required this.title, required this.subtitle, required this.icon, this.onTap});
  final String kind, title, subtitle;
  final IconData icon;
  final VoidCallback? onTap;
}
