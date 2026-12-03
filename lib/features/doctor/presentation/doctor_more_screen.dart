import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/pawora_card.dart';
import 'doctor_practice_screen.dart';
import 'doctor_tools_screen.dart';
import 'doctor_clinical_screen.dart';
import '../domain/clinical_models.dart';
import '../../../core/presentation/status_settings_screen.dart';
import '../../feedback/presentation/feedback_screen.dart';
import '../../analytics/presentation/health_analytics_screen.dart';

class DoctorMoreScreen extends StatelessWidget {
  const DoctorMoreScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('More')),
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        const Text('Practice management and additional tools.',
          style: TextStyle(color: AppColors.textMuted)),
        const SizedBox(height: AppSpacing.md),
        _MoreItem(
          icon: LucideIcons.heartPulse,
          title: 'Treatments',
          description: 'Create, update and review patient treatment plans.',
          onTap: () => _open(context, const DoctorClinicalScreen(initialKind: ClinicalEntryKind.treatment)),
        ),
        const SizedBox(height: AppSpacing.sm),
        _MoreItem(
          icon: LucideIcons.listChecks,
          title: 'Settings',
          description: 'Manage statuses, reminder defaults, preferred times and pet profile options.',
          onTap: () => _open(context, const StatusSettingsScreen()),
        ),
        const SizedBox(height: AppSpacing.sm),
        _MoreItem(
          icon: LucideIcons.activity,
          title: 'Healthcare & practice',
          description: 'Vitals, vaccines, laboratory, preventive care and billing.',
          onTap: () => _open(context, const DoctorPracticeScreen()),
        ),
        const SizedBox(height: AppSpacing.sm),
        _MoreItem(
          icon: LucideIcons.bellRing,
          title: 'Reminders & reports',
          description: 'Follow-ups, due reminders and practice summary reports.',
          onTap: () => _open(context, const DoctorToolsScreen()),
        ),
        const SizedBox(height: AppSpacing.sm),
        _MoreItem(
          icon: LucideIcons.stethoscope,
          title: 'Doctor & clinic profile',
          description: 'Professional details, clinic contact information and services.',
          onTap: () => _open(context, const DoctorPracticeScreen(initialSection: 5)),
        ),
        const SizedBox(height: AppSpacing.sm),
        _MoreItem(
          icon: LucideIcons.chartNoAxesCombined,
          title: 'Health analytics & reports',
          description: 'Review patient health trends, clinical activity and practice billing; export PDF reports.',
          onTap: () => _open(context, const HealthAnalyticsScreen(isDoctor: true)),
        ),
        const SizedBox(height: AppSpacing.sm),
        _MoreItem(
          icon: LucideIcons.messageCircle,
          title: 'Feedback & feature requests',
          description: 'Share feedback, report a problem or suggest a new feature.',
          onTap: () => _open(context, const FeedbackScreen()),
        ),
      ],
    ),
  );
}

class _MoreItem extends StatelessWidget {
  const _MoreItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: PaworaCard(
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(
                    color: AppColors.text, fontWeight: FontWeight.w900,
                  )),
                  const SizedBox(height: 3),
                  Text(description, style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 12, height: 1.35,
                  )),
                ],
              ),
            ),
            const Icon(LucideIcons.chevronRight, color: AppColors.textMuted),
          ],
        ),
      ),
    ),
  );
}
