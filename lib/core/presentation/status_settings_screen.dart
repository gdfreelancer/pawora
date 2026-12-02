import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../data/status_catalog_store.dart';
import 'pet_attribute_settings_screen.dart';
import 'reminder_settings_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/pawora_card.dart';
import '../widgets/app_record_actions.dart';

class StatusSettingsScreen extends StatelessWidget {
  const StatusSettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
      const Text('Manage appointment, treatment, reminder and pet profile options.',
        style: TextStyle(color: AppColors.textMuted)),
      const SizedBox(height: AppSpacing.md),
      _StatusSettingTile(title: 'Appointment statuses', description: 'Add, rename or remove appointment status options.',
        icon: LucideIcons.calendarCheck, treatment: false),
      const SizedBox(height: AppSpacing.sm),
      _StatusSettingTile(title: 'Treatment statuses', description: 'Manage treatment plan progress statuses.',
        icon: LucideIcons.heartPulse, treatment: true),
      const SizedBox(height: AppSpacing.sm),
      InkWell(borderRadius: BorderRadius.circular(18), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReminderSettingsScreen())),
        child: PaworaCard(child: Row(children: [
          Container(width: 44, height: 44, decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle), child: const Icon(LucideIcons.bellRing, color: AppColors.primary)),
          const SizedBox(width: AppSpacing.md),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Reminder settings', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
            SizedBox(height: 3), Text('Default switches and preferred notification times', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
          ])),
          const Icon(LucideIcons.chevronRight, color: AppColors.textMuted),
        ]))),
      const SizedBox(height: AppSpacing.sm),
      InkWell(borderRadius: BorderRadius.circular(18), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PetAttributeSettingsScreen())),
        child: PaworaCard(child: Row(children: [
          Container(width: 44, height: 44, decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle), child: const Icon(LucideIcons.pawPrint, color: AppColors.primary)),
          const SizedBox(width: AppSpacing.md),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Pet profile options', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
            SizedBox(height: 3), Text('Manage species, breed, color and sex lists', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
          ])),
          const Icon(LucideIcons.chevronRight, color: AppColors.textMuted),
        ]))),
    ]),
  );
}

class _StatusSettingTile extends StatelessWidget {
  const _StatusSettingTile({required this.title, required this.description, required this.icon, required this.treatment});
  final String title, description;
  final IconData icon;
  final bool treatment;
  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(18),
    onTap: () => Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => StatusListScreen(treatment: treatment, title: title))),
    child: PaworaCard(child: Row(children: [
      Container(width: 44, height: 44, decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
        child: Icon(icon, color: AppColors.primary)),
      const SizedBox(width: AppSpacing.md),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
        const SizedBox(height: 3),
        Text(description, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
      ])),
      const Icon(LucideIcons.chevronRight, color: AppColors.textMuted),
    ])),
  );
}

class StatusListScreen extends StatelessWidget {
  const StatusListScreen({super.key, required this.treatment, required this.title});
  final bool treatment;
  final String title;

  Future<void> _edit(BuildContext context, {String? existing}) async {
    final controller = TextEditingController(text: existing ?? '');
    final saved = await showModalBottomSheet<bool>(
      context: context, isScrollControlled: true, useSafeArea: true, showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.lg),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(existing == null ? 'Add status' : 'Edit status', style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: AppSpacing.md),
          TextField(controller: controller, autofocus: true, textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Status name', hintText: 'Enter a unique status')),
          const SizedBox(height: AppSpacing.md),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save status'))),
        ]),
      ),
    );
    if (saved == true && context.mounted) {
      final store = StatusCatalogStore.instance;
      final ok = existing == null ? store.add(treatment, controller.text) : store.update(treatment, existing, controller.text);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Status saved.' : 'Enter a name that is not already in this list.')));
    }
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: StatusCatalogStore.instance,
    builder: (context, _) {
      final statuses = StatusCatalogStore.instance.statuses(treatment);
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _edit(context), backgroundColor: AppColors.primary, foregroundColor: Colors.white,
          icon: const Icon(LucideIcons.plus), label: const Text('Add status')),
        body: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: statuses.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final status = statuses[index];
            return PaworaCard(child: Row(children: [
              const Icon(LucideIcons.circleDot, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(status, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text))),
              AppRecordActions(onEdit: () => _edit(context, existing: status),
                onDelete: () {
                  if (statuses.length <= 1) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Keep at least one status in the list.')));
                    return;
                  }
                  StatusCatalogStore.instance.remove(treatment, status);
                }),
            ]));
          },
        ),
      );
    },
  );
}
