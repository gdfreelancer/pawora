import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/services/role_manager.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pawora_card.dart';
import '../../../../core/widgets/section_title.dart';

class DoctorDashboardScreen extends StatelessWidget {
  const DoctorDashboardScreen({super.key});

  Future<void> _changeRole(BuildContext context) async {
    await RoleManager.clearRole();
    if (!context.mounted) return;
    Navigator.of(context).pushReplacementNamed('/role-selection');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pawora'), actions: [
      IconButton(tooltip: 'Change role', onPressed: () => _changeRole(context),
        icon: const Icon(LucideIcons.settings2, color: AppColors.primary)),
      const SizedBox(width: AppSpacing.xs),
    ]),
    body: ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
      Text('Welcome, Veterinarian!', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
      const SizedBox(height: AppSpacing.xs),
      Text('Your practice, thoughtfully organized.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted)),
      const SizedBox(height: AppSpacing.xl),
      const PaworaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(LucideIcons.stethoscope, color: AppColors.primary, size: 28),
        SizedBox(height: AppSpacing.sm),
        Text('Your practice workspace', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.text)),
        SizedBox(height: AppSpacing.xs),
        Text('Patient profiles, appointments and clinical tools will appear here as we build the next phases.',
          style: TextStyle(color: AppColors.textMuted, height: 1.45)),
      ])),
      const SizedBox(height: AppSpacing.xl),
      const SectionTitle(title: 'Getting started'),
      const SizedBox(height: AppSpacing.sm),
      const _SetupTile(icon: LucideIcons.pawPrint, title: 'Set up your patient list', subtitle: 'Organize dog, cat, horse and other patients.'),
      const SizedBox(height: AppSpacing.sm),
      const _SetupTile(icon: LucideIcons.calendarDays, title: 'Manage your appointments', subtitle: 'Plan consultations and follow-ups.'),
    ]),
  );
}

class _SetupTile extends StatelessWidget {
  const _SetupTile({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title, subtitle;

  @override
  Widget build(BuildContext context) => PaworaCard(child: Row(children: [
    Container(width: 44, height: 44,
      decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
      child: Icon(icon, color: AppColors.primary, size: 21)),
    const SizedBox(width: AppSpacing.md),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
      const SizedBox(height: 3),
      Text(subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
    ])),
  ]));
}
