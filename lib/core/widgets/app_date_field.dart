import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

class AppDateField extends StatelessWidget {
  const AppDateField({super.key, required this.label, required this.value, required this.onChanged, this.firstDate, this.lastDate});
  final String label; final DateTime? value; final ValueChanged<DateTime?> onChanged; final DateTime? firstDate; final DateTime? lastDate;
  String _format(DateTime date) => '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(context: context, initialDate: value ?? now, firstDate: firstDate ?? DateTime(1980), lastDate: lastDate ?? DateTime(now.year + 15),
      builder: (context, child) => Theme(data: Theme.of(context).copyWith(
        datePickerTheme: DatePickerThemeData(backgroundColor: AppColors.surface, headerBackgroundColor: AppColors.primarySoft, headerForegroundColor: AppColors.text, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)), todayForegroundColor: const WidgetStatePropertyAll(AppColors.primary), todayBorder: const BorderSide(color: AppColors.primary), dayForegroundColor: const WidgetStatePropertyAll(AppColors.text), yearForegroundColor: const WidgetStatePropertyAll(AppColors.text)),
        colorScheme: Theme.of(context).colorScheme.copyWith(primary: AppColors.primary, onPrimary: Colors.white)), child: child!));
    if (picked != null) onChanged(picked);
  }
  @override Widget build(BuildContext context) => InkWell(onTap: () => _pick(context), borderRadius: BorderRadius.circular(AppRadius.lg), child: Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13), decoration: BoxDecoration(color: AppColors.surfaceSoft, borderRadius: BorderRadius.circular(AppRadius.lg), border: Border.all(color: AppColors.border)),
    child: Row(children: [const Icon(LucideIcons.calendarDays, color: AppColors.primary, size: 19), const SizedBox(width: AppSpacing.sm), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w700)), const SizedBox(height: 3),
      Text(value == null ? 'Choose date' : _format(value!), style: TextStyle(color: value == null ? AppColors.textMuted : AppColors.text, fontSize: 14, fontWeight: FontWeight.w700)),
    ])), const Icon(LucideIcons.chevronRight, color: AppColors.textMuted, size: 18)]),
  ));
}