import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../data/pet_attribute_catalog_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/pawora_card.dart';
import '../widgets/app_record_actions.dart';

class PetAttributeSettingsScreen extends StatelessWidget {
  const PetAttributeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pet profile options')),
    body: ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
      const Text('Manage the options available when creating or editing pet and patient profiles.',
        style: TextStyle(color: AppColors.textMuted)),
      const SizedBox(height: AppSpacing.md),
      for (final kind in PetAttributeKind.values) ...[
        _AttributeTile(kind: kind),
        const SizedBox(height: AppSpacing.sm),
      ],
    ]),
  );
}

class _AttributeTile extends StatelessWidget {
  const _AttributeTile({required this.kind});
  final PetAttributeKind kind;
  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(18),
    onTap: () => Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PetAttributeListScreen(kind: kind))),
    child: PaworaCard(child: Row(children: [
      Container(width: 44, height: 44, decoration: const BoxDecoration(
        color: AppColors.primarySoft, shape: BoxShape.circle),
        child: Icon(_icon, color: AppColors.primary)),
      const SizedBox(width: AppSpacing.md),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(kind.label, style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
        const SizedBox(height: 3),
        Text('Add, edit or remove ${kind.label.toLowerCase()} options',
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
      ])),
      const Icon(LucideIcons.chevronRight, color: AppColors.textMuted),
    ])),
  );

  IconData get _icon => switch (kind) {
    PetAttributeKind.species => LucideIcons.pawPrint,
    PetAttributeKind.breed => LucideIcons.pawPrint,
    PetAttributeKind.color => LucideIcons.palette,
    PetAttributeKind.sex => LucideIcons.userRound,
  };
}

class PetAttributeListScreen extends StatelessWidget {
  const PetAttributeListScreen({super.key, required this.kind});
  final PetAttributeKind kind;

  Future<void> _edit(BuildContext context, {String? existing}) async {
    final controller = TextEditingController(text: existing ?? '');
    final saved = await showModalBottomSheet<bool>(
      context: context, isScrollControlled: true, useSafeArea: true, showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg,
          MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.lg),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(existing == null ? 'Add ${kind.label.toLowerCase()}' : 'Edit ${kind.label.toLowerCase()}',
            style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: AppSpacing.md),
          TextField(controller: controller, autofocus: true, textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: kind.label, hintText: 'Enter a unique ${kind.label.toLowerCase()}')),
          const SizedBox(height: AppSpacing.md),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true), child: const Text('Save'))),
        ]),
      ),
    );
    if (saved == true && context.mounted) {
      final store = PetAttributeCatalogStore.instance;
      final ok = existing == null ? store.add(kind, controller.text) : store.update(kind, existing, controller.text);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? '${kind.label} saved.' : 'Enter a name that is not already in this list.')));
    }
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: PetAttributeCatalogStore.instance,
    builder: (context, _) {
      final values = PetAttributeCatalogStore.instance.options(kind);
      return Scaffold(
        appBar: AppBar(title: Text('${kind.label} list')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _edit(context), backgroundColor: AppColors.primary,
          foregroundColor: Colors.white, icon: const Icon(LucideIcons.plus), label: const Text('Add')),
        body: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg), itemCount: values.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final value = values[index];
            return PaworaCard(child: Row(children: [
              const Icon(LucideIcons.circleDot, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(value, style: const TextStyle(
                fontWeight: FontWeight.w800, color: AppColors.text))),
              AppRecordActions(onEdit: () => _edit(context, existing: value), onDelete: () {
                if (values.length <= 1) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Keep at least one option in this list.')));
                  return;
                }
                PetAttributeCatalogStore.instance.remove(kind, value);
              }),
            ]));
          },
        ),
      );
    },
  );
}
