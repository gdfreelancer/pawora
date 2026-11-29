import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

class PaworaCard extends StatelessWidget {
  const PaworaCard({super.key, required this.child, this.padding = const EdgeInsets.all(AppSpacing.md)});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      border: Border.all(color: AppColors.border),
      boxShadow: [BoxShadow(
        color: const Color(0xFFE9CDBB).withValues(alpha: .12),
        blurRadius: 18, offset: const Offset(0, 6),
      )],
    ),
    child: child,
  );
}
