import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pawora_card.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/app_select_field.dart';
import '../data/pet_store.dart';
import '../domain/pet.dart';
import 'pet_detail_screen.dart';
import 'pet_form_screen.dart';

class PetListScreen extends StatefulWidget {
  const PetListScreen({super.key});
  @override
  State<PetListScreen> createState() => _PetListScreenState();
}

class _PetListScreenState extends State<PetListScreen> {
  final _search = TextEditingController();
  PetSpecies? _filter;
  PetLifecycleStatus? _statusFilter;

  @override
  void dispose() { _search.dispose(); super.dispose(); }

  Future<void> _addPet() async {
    final pet = await Navigator.of(context).push<Pet>(
      MaterialPageRoute(builder: (_) => const PetFormScreen()),
    );
    if (pet != null) PetStore.instance.add(pet);
  }

  Future<void> _openPet(Pet pet) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => PetDetailScreen(
      pet: pet,
      onUpdated: PetStore.instance.update,
      onDeleted: () => PetStore.instance.remove(pet.id),
    )));
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: PetStore.instance,
    builder: (context, _) {
      final pets = PetStore.instance.pets.where((pet) {
        final query = _search.text.toLowerCase().trim();
        return (query.isEmpty || [pet.name, pet.breed, pet.microchip, pet.allergies, pet.chronicConditions].any((value) => value.toLowerCase().contains(query))) &&
          (_filter == null || pet.species == _filter) && (_statusFilter == null || pet.status == _statusFilter);
      }).toList();
      return Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
          child: Row(children: [
            Expanded(child: Text('Your pets', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900))),
            Text('${PetStore.instance.pets.length} pets', style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w700)),
          ]),
        ),
        Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: TextField(controller: _search, onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(prefixIcon: Icon(LucideIcons.search, color: AppColors.primary),
              hintText: 'Search pets by name or breed'))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg), child: AppSelectField<PetLifecycleStatus?>(label: 'Filter by status', value: _statusFilter, items: [null, ...PetLifecycleStatus.values], itemLabel: (value) => value?.label ?? 'All statuses', onChanged: (value) => setState(() => _statusFilter = value))),
        SizedBox(height: 58, child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          scrollDirection: Axis.horizontal,
          children: [
            _FilterChip(label: 'All', selected: _filter == null, onTap: () => setState(() => _filter = null)),
            for (final species in PetSpecies.values)
              _FilterChip(label: species.label, selected: _filter == species, onTap: () => setState(() => _filter = species)),
          ],
        )),
        Expanded(child: pets.isEmpty ? _EmptyPets(onAdd: _addPet, hasAny: PetStore.instance.pets.isNotEmpty) :
          ListView.separated(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xxl),
            itemCount: pets.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) => _PetTile(pet: pets[index], onTap: () => _openPet(pets[index])),
          )),
      ]);
    },
  );
}

class _PetTile extends StatelessWidget {
  const _PetTile({required this.pet, required this.onTap});
  final Pet pet;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(22), onTap: onTap,
    child: PaworaCard(child: Row(children: [
      Container(width: 72, height: 72, padding: const EdgeInsets.all(10),
        decoration: const BoxDecoration(color: AppColors.surfaceSoft, shape: BoxShape.circle),
        child: pet.imagePath == null ? SvgPicture.asset(pet.species.asset) : ClipOval(child: Image.file(File(pet.imagePath!), fit: BoxFit.cover))),
      const SizedBox(width: AppSpacing.md),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(pet.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.text)),
        const SizedBox(height: 3),
        Text('${pet.breed.isEmpty ? pet.speciesLabel : pet.breed} • ${pet.gender} • ${pet.status.label}',
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        const SizedBox(height: 7),
        Text(pet.ageLabel, style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: pet.profileCompleteness / 100, minHeight: 4, backgroundColor: AppColors.surfaceSoft, color: AppColors.primary)),
      ])),
      const Icon(LucideIcons.chevronRight, color: AppColors.textMuted, size: 20),
    ])),
  );
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: AppSpacing.xs),
    child: ChoiceChip(label: Text(label), selected: selected, showCheckmark: false, onSelected: (_) => onTap(),
      selectedColor: AppColors.primarySoft, backgroundColor: AppColors.surface,
      side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
      labelStyle: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w700)),
  );
}

class _EmptyPets extends StatelessWidget {
  const _EmptyPets({required this.onAdd, required this.hasAny});
  final VoidCallback onAdd;
  final bool hasAny;
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(AppSpacing.xl),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 112, height: 112, padding: const EdgeInsets.all(15),
        decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
        child: SvgPicture.asset('assets/images/pets/dog.svg')),
      const SizedBox(height: AppSpacing.md),
      Text(hasAny ? 'No pets found' : 'Your pet family starts here',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
      const SizedBox(height: AppSpacing.xs),
      Text(hasAny ? 'Try another search or species filter.' : 'Add your dog, cat or horse to create their profile.',
        textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted)),
      if (!hasAny) ...[
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(label: 'Add your first pet', onPressed: onAdd,
          leading: const Icon(LucideIcons.plus, size: 18, color: Colors.white)),
      ],
    ]),
  ));
}
