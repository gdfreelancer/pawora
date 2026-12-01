import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

/// Consistent, compact actions for editable list records.
class AppRecordActions extends StatelessWidget {
  const AppRecordActions({super.key, this.onEdit, this.onDelete});
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (onEdit != null)
        _ActionButton(
          tooltip: 'Edit',
          icon: LucideIcons.pencil,
          color: AppColors.primary,
          onPressed: onEdit!,
        ),
      if (onEdit != null && onDelete != null)
        const SizedBox(width: 6),
      if (onDelete != null)
        _ActionButton(
          tooltip: 'Delete',
          icon: LucideIcons.trash2,
          color: AppColors.error,
          onPressed: onDelete!,
        ),
    ],
  );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onPressed,
  });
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
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(icon, size: 17, color: color),
        ),
      ),
    ),
  );
}
