import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_radius.dart';

class AppSelectField<T> extends StatelessWidget {
  const AppSelectField({super.key, required this.label, required this.value, required this.items, required this.itemLabel, required this.onChanged, this.leading, this.enabled = true});
  final String label;
  final T value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T> onChanged;
  final Widget? leading;
  final bool enabled;

  Future<void> _open(BuildContext context) async {
    if (!enabled) return;
    final selected = await showModalBottomSheet<T>(
      context: context, useSafeArea: true, isScrollControlled: true,
      backgroundColor: AppColors.surface, barrierColor: AppColors.text.withValues(alpha: .18),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl))),
      builder: (sheetContext) => SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(8)))),
          const SizedBox(height: AppSpacing.md),
          Text(label, style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: AppSpacing.sm),
          ConstrainedBox(constraints: const BoxConstraints(maxHeight: 360), child: ListView.separated(shrinkWrap: true, itemCount: items.length, separatorBuilder: (_, __) => const SizedBox(height: 4), itemBuilder: (context, index) {
            final item = items[index]; final selected = item == value;
            return Material(color: selected ? AppColors.primarySoft : Colors.transparent, borderRadius: BorderRadius.circular(AppRadius.md),
              child: InkWell(borderRadius: BorderRadius.circular(AppRadius.md), onTap: () => Navigator.pop(sheetContext, item),
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 14), child: Row(children: [
                  Expanded(child: Text(itemLabel(item), style: TextStyle(color: AppColors.text, fontWeight: selected ? FontWeight.w800 : FontWeight.w600))),
                  if (selected) const Icon(LucideIcons.check, color: AppColors.primary, size: 19),
                ]))),
            );
          })),
        ]),
      )),
    );
    if (selected != null) onChanged(selected);
  }

  @override Widget build(BuildContext context) => Semantics(button: true, label: '$label: ${itemLabel(value)}', child: InkWell(
    onTap: enabled ? () => _open(context) : null, borderRadius: BorderRadius.circular(AppRadius.lg),
    child: AnimatedContainer(duration: const Duration(milliseconds: 180), curve: Curves.easeOut, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(color: enabled ? AppColors.surfaceSoft : AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.lg), border: Border.all(color: AppColors.border)),
      child: Row(children: [if (leading != null) ...[leading!, const SizedBox(width: AppSpacing.sm)], Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w700)), const SizedBox(height: 3),
        Text(itemLabel(value), style: const TextStyle(color: AppColors.text, fontSize: 14, fontWeight: FontWeight.w700)),
      ])), const Icon(LucideIcons.chevronDown, color: AppColors.primary, size: 23)]),
    ),
  ));
}