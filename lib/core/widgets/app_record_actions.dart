import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

/// Consistent, compact actions for editable list records.
class AppRecordActions extends StatelessWidget {
  const AppRecordActions({super.key, this.onEdit, this.onDelete});
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await AppDeleteConfirmation.show(context);
    if (confirmed && context.mounted) onDelete?.call();
  }

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (onEdit != null)
        _ActionButton(tooltip: 'Edit', icon: LucideIcons.pencil,
          color: AppColors.primary, onPressed: onEdit!),
      if (onEdit != null && onDelete != null) const SizedBox(width: 6),
      if (onDelete != null)
        _ActionButton(tooltip: 'Delete', icon: LucideIcons.trash2,
          color: AppColors.error, onPressed: () => _confirmDelete(context)),
    ],
  );
}

class AppDeleteConfirmation {
  static Future<bool> show(BuildContext context, {
    String title = 'Delete this item?',
    String message = 'This item will be permanently removed from this device. This action cannot be undone.',
    String confirmLabel = 'Delete',
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        icon: Container(
          width: 48, height: 48,
          decoration: BoxDecoration(color: AppColors.error.withValues(alpha: .10), shape: BoxShape.circle),
          child: const Icon(LucideIcons.trash2, color: AppColors.error, size: 22),
        ),
        title: Text(title, textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
        content: Text(message, textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textMuted, height: 1.4)),
        actionsPadding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        actions: [
          Row(children: [
            Expanded(child: OutlinedButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Keep it'),
            )),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(confirmLabel),
            )),
          ]),
        ],
      ),
    );
    return result == true;
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.tooltip, required this.icon, required this.color, required this.onPressed});
  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: color.withValues(alpha: .09),
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: SizedBox(width: 38, height: 38, child: Icon(icon, size: 17, color: color)),
      ),
    ),
  );
}
