import 'package:flutter/material.dart';
import '../theme/app_spacing.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key, required this.label, required this.onPressed,
    this.leading, this.isExpanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: isExpanded ? double.infinity : null,
    child: ElevatedButton(
      onPressed: onPressed,
      child: Row(
        mainAxisSize: isExpanded ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: AppSpacing.xs)],
          Text(label),
        ],
      ),
    ),
  );
}
