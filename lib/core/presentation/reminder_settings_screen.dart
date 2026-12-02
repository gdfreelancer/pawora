import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../notifications/reminder_settings_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/app_record_actions.dart';
import '../widgets/pawora_card.dart';
import '../widgets/app_select_field.dart';

class ReminderSettingsScreen extends StatefulWidget {
  const ReminderSettingsScreen({super.key});
  @override
  State<ReminderSettingsScreen> createState() => _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState extends State<ReminderSettingsScreen> {
  Future<void> _showPreferredTimeForm({int? existingMinutes}) async {
    final settings = ReminderSettingsStore.instance;
    final labelController = TextEditingController(
      text: existingMinutes == null ? '' : settings.labelFor(existingMinutes),
    );
    final hoursController = TextEditingController(
      text: existingMinutes == null ? '' : (existingMinutes ~/ 60).toString(),
    );
    final minutesController = TextEditingController(
      text: existingMinutes == null ? '' : (existingMinutes % 60).toString(),
    );
    final formKey = GlobalKey<FormState>();

    final result = await showModalBottomSheet<_PreferredTimeInput>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.lg,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  existingMinutes == null ? 'Add preferred reminder time' : 'Edit preferred reminder time',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: labelController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Label', hintText: 'e.g. Before clinic visit'),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Enter a label' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                const Text('Reminder time', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: hoursController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Hours', hintText: '0'),
                        validator: (value) {
                          final parsed = int.tryParse((value ?? '').trim().isEmpty ? '0' : value!.trim());
                          if (parsed == null || parsed < 0) return 'Use 0 or more';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: TextFormField(
                        controller: minutesController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Minutes', hintText: '0'),
                        validator: (value) {
                          final parsed = int.tryParse((value ?? '').trim().isEmpty ? '0' : value!.trim());
                          if (parsed == null || parsed < 0 || parsed > 59) return 'Use 0–59';
                          final hours = int.tryParse(hoursController.text.trim().isEmpty ? '0' : hoursController.text.trim()) ?? 0;
                          if (hours == 0 && parsed == 0) return 'Enter a time';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  'For times under one hour, enter minutes only. For longer times, combine hours and minutes.',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (!formKey.currentState!.validate()) return;
                      final hours = int.tryParse(hoursController.text.trim().isEmpty ? '0' : hoursController.text.trim()) ?? 0;
                      final minutes = int.tryParse(minutesController.text.trim().isEmpty ? '0' : minutesController.text.trim()) ?? 0;
                      Navigator.pop(ctx, _PreferredTimeInput(
                        label: labelController.text.trim(),
                        totalMinutes: hours * 60 + minutes,
                      ));
                    },
                    child: Text(existingMinutes == null ? 'Add preferred time' : 'Save changes'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    labelController.dispose();
    hoursController.dispose();
    minutesController.dispose();
    if (result == null || !mounted) return;

    final success = existingMinutes == null
        ? await settings.addPreferredLeadTime(result.totalMinutes, label: result.label)
        : await settings.updatePreferredLeadTime(existingMinutes, result.totalMinutes, label: result.label);
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This reminder time already exists. Choose a different duration.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: ReminderSettingsStore.instance,
    builder: (context, _) {
      final settings = ReminderSettingsStore.instance;
      return Scaffold(
        appBar: AppBar(title: const Text('Reminder settings')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showPreferredTimeForm(),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(LucideIcons.plus),
          label: const Text('Add preferred time'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            const Text(
              'Choose the default reminder behaviour for new records. Each appointment or treatment plan can override its own reminder.',
              style: TextStyle(color: AppColors.textMuted, height: 1.4),
            ),
            const SizedBox(height: AppSpacing.md),
            PaworaCard(child: Column(children: [
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Appointments', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
                subtitle: const Text('Enable reminders by default for new appointments', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                value: settings.appointmentDefault,
                activeTrackColor: AppColors.primary,
                onChanged: settings.setAppointmentDefault,
              ),
              const Divider(height: 1),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Treatment plans', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
                subtitle: const Text('Enable reminders by default for new treatment plans', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                value: settings.treatmentDefault,
                activeTrackColor: AppColors.primary,
                onChanged: settings.setTreatmentDefault,
              ),
            ])),
            const SizedBox(height: AppSpacing.lg),
            Row(children: [
              const Expanded(child: Text('Preferred reminder times', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.text))),
              Text('${settings.preferredLeadTimes.length} options', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
            ]),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'Each option has a custom label and a duration. These options appear in appointment and treatment plan forms.',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: AppSpacing.sm),
            ...settings.preferredLeadTimes.map((minutes) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: PaworaCard(
                child: Row(children: [
                  const Icon(LucideIcons.clock, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(settings.labelFor(minutes), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
                      const SizedBox(height: 2),
                      Text('${_durationLabel(minutes)} before', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                    ],
                  )),
                  if (settings.defaultLeadMinutes == minutes)
                    const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: Text('Default', style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w800)),
                    ),
                  AppRecordActions(
                    onEdit: () => _showPreferredTimeForm(existingMinutes: minutes),
                    onDelete: settings.preferredLeadTimes.length > 1
                        ? () => settings.removePreferredLeadTime(minutes)
                        : null,
                  ),
                ]),
              ),
            )),
            const SizedBox(height: AppSpacing.lg),
            const Text('New record default lead time', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
            const SizedBox(height: AppSpacing.xs),
            AppSelectField<int>(
              label: 'Default notification time',
              value: settings.defaultLeadMinutes,
              items: settings.preferredLeadTimes,
              itemLabel: (minutes) => '${settings.labelFor(minutes)} (${_durationLabel(minutes)} before)',
              onChanged: settings.setDefaultLeadMinutes,
            ),
            const SizedBox(height: 90),
          ],
        ),
      );
    },
  );

  String _durationLabel(int minutes) {
    if (minutes < 60) return '$minutes ${minutes == 1 ? 'minute' : 'minutes'}';
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    if (rest == 0) return '$hours ${hours == 1 ? 'hour' : 'hours'}';
    return '$hours h $rest min';
  }
}

class _PreferredTimeInput {
  const _PreferredTimeInput({required this.label, required this.totalMinutes});
  final String label;
  final int totalMinutes;
}
