import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pawora_card.dart';
import '../domain/pet.dart';
import 'pet_form_screen.dart';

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
        Text('${pet.breed.isEmpty ? pet.species.label : pet.breed} • ${pet.gender}',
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
        _InfoRow(label: 'Species', value: pet.species.label),
        _InfoRow(label: 'Breed', value: pet.breed.isEmpty ? 'Not added' : pet.breed),
        _InfoRow(label: 'Date of birth', value: pet.dateOfBirth == null ? 'Not added' : '${pet.dateOfBirth!.day}/${pet.dateOfBirth!.month}/${pet.dateOfBirth!.year}'),
        _InfoRow(label: 'Color', value: pet.color.isEmpty ? 'Not added' : pet.color),
        _InfoRow(label: 'Microchip', value: pet.microchip.isEmpty ? 'Not added' : pet.microchip),
        _InfoRow(label: 'Notes', value: pet.notes.isEmpty ? 'No notes yet' : pet.notes, last: true),
      ])),
      const SizedBox(height: AppSpacing.lg),
      Text('Health and care', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
      const SizedBox(height: AppSpacing.sm),
      const PaworaCard(child: Text('Health records, vaccinations, treatments and daily care tracking will be available in the upcoming owner phases.',
        style: TextStyle(color: AppColors.textMuted, height: 1.5))),
    ]),
  );

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (context) => SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Delete pet profile?', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.text)),
          const SizedBox(height: AppSpacing.sm),
          Text('This will remove ${pet.name} from the current in-memory list.',
            textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: AppSpacing.lg),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep pet'))),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: ElevatedButton(onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error), child: const Text('Delete'))),
          ]),
        ]),
      )),
    );
    if (confirmed == true) {
      widget.onDeleted();
      if (context.mounted) Navigator.pop(context);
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
