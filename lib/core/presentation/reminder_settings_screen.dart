import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../notifications/reminder_settings_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/app_record_actions.dart';
import '../widgets/pawora_card.dart';

class ReminderSettingsScreen extends StatefulWidget {
  const ReminderSettingsScreen({super.key});
  @override
  State<ReminderSettingsScreen> createState() => _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState extends State<ReminderSettingsScreen> {
  Future<void> _addTime() async {
    final controller = TextEditingController();
    final value = await showModalBottomSheet<int>(
      context: context, isScrollControlled: true, useSafeArea: true, showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.lg),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Add preferred reminder time', style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: AppSpacing.md),
          TextField(controller: controller, autofocus: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Minutes before', hintText: 'e.g. 90')),
          const SizedBox(height: AppSpacing.md),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => Navigator.pop(ctx, int.tryParse(controller.text.trim())), child: const Text('Add time'))),
        ]),
      ),
    );
    controller.dispose();
    if (value == null || !mounted) return;
    final added = await ReminderSettingsStore.instance.addPreferredLeadTime(value);
    if (!added && mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a unique time greater than zero.')));
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: ReminderSettingsStore.instance,
    builder: (context, _) {
      final settings = ReminderSettingsStore.instance;
      return Scaffold(
        appBar: AppBar(title: const Text('Reminder settings')),
        floatingActionButton: FloatingActionButton.extended(onPressed: _addTime, backgroundColor: AppColors.primary, foregroundColor: Colors.white, icon: const Icon(LucideIcons.plus), label: const Text('Add preferred time')),
        body: ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
          const Text('Choose the default reminder behaviour for new records. Each appointment or treatment plan can override its own reminder.', style: TextStyle(color: AppColors.textMuted, height: 1.4)),
          const SizedBox(height: AppSpacing.md),
          PaworaCard(child: Column(children: [
            SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, title: const Text('Appointments', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)), subtitle: const Text('Enable reminders by default for new appointments', style: TextStyle(fontSize: 12, color: AppColors.textMuted)), value: settings.appointmentDefault, activeTrackColor: AppColors.primary, onChanged: settings.setAppointmentDefault),
            const Divider(height: 1),
            SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, title: const Text('Treatment plans', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)), subtitle: const Text('Enable reminders by default for new treatment plans', style: TextStyle(fontSize: 12, color: AppColors.textMuted)), value: settings.treatmentDefault, activeTrackColor: AppColors.primary, onChanged: settings.setTreatmentDefault),
          ])),
          const SizedBox(height: AppSpacing.lg),
          Row(children: [const Expanded(child: Text('Preferred reminder times', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.text))), Text('${settings.preferredLeadTimes.length} options', style: const TextStyle(fontSize: 11, color: AppColors.textMuted))]),
          const SizedBox(height: AppSpacing.xs),
          const Text('These options appear in appointment and treatment forms. Add times in minutes; 60 minutes equals 1 hour.', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
          const SizedBox(height: AppSpacing.sm),
          ...settings.preferredLeadTimes.map((minutes) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: PaworaCard(child: Row(children: [
              const Icon(LucideIcons.clock, color: AppColors.primary), const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(_label(minutes), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text))),
              if (settings.defaultLeadMinutes == minutes) const Padding(padding: EdgeInsets.only(right: 8), child: Text('Default', style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w800))),
              if (settings.preferredLeadTimes.length > 1) AppRecordActions(onDelete: () => settings.removePreferredLeadTime(minutes)),
            ])),
          )),
          const SizedBox(height: AppSpacing.lg),
          const Text('New record default lead time', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<int>(
            value: settings.defaultLeadMinutes,
            decoration: const InputDecoration(labelText: 'Default notification time'),
            items: settings.preferredLeadTimes.map((v) => DropdownMenuItem(value: v, child: Text(_label(v)))).toList(),
            onChanged: (value) { if (value != null) settings.setDefaultLeadMinutes(value); },
          ),
          const SizedBox(height: 90),
        ]),
      );
    },
  );

  String _label(int minutes) {
    if (minutes < 60) return '$minutes minutes before';
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    if (rest == 0) return '$hours ${hours == 1 ? "hour" : "hours"} before';
    return '$hours h $rest min before';
  }
}
