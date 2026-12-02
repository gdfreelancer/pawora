import 'package:flutter/material.dart';
import '../notifications/record_reminder.dart';
import '../notifications/reminder_settings_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'app_select_field.dart';

class RecordReminderField extends StatefulWidget {
  const RecordReminderField({super.key, required this.value, required this.onChanged, required this.targetLabel});
  final RecordReminder value;
  final ValueChanged<RecordReminder> onChanged;
  final String targetLabel;
  @override
  State<RecordReminderField> createState() => _RecordReminderFieldState();
}

class _RecordReminderFieldState extends State<RecordReminderField> {
  static const customValue = -1;
  @override
  Widget build(BuildContext context) {
    final settings = ReminderSettingsStore.instance;
    final selected = widget.value.customAt == null ? widget.value.leadMinutes ?? settings.defaultLeadMinutes : customValue;
    final options = [...settings.preferredLeadTimes];
    if (widget.value.customAt == null && !options.contains(selected)) options.add(selected);
    options.add(customValue);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(color: AppColors.surfaceSoft, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Enable reminder', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
          subtitle: const Text('Show a local notification for this record', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
          value: widget.value.enabled,
          activeTrackColor: AppColors.primary,
          onChanged: (enabled) => widget.onChanged(RecordReminder(enabled: enabled, leadMinutes: widget.value.leadMinutes, customAt: widget.value.customAt)),
        ),
        if (widget.value.enabled) ...[
          const SizedBox(height: AppSpacing.sm),
          const Text('When should the reminder appear?', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
          const SizedBox(height: AppSpacing.xs),
          AppSelectField<int>(
            label: 'Reminder time',
            value: selected,
            items: options,
            itemLabel: (minutes) => minutes == customValue ? 'Custom date & time' : '${settings.labelFor(minutes)} (${_leadLabel(minutes)})',
            onChanged: (minutes) async {
              if (minutes == customValue) {
                final date = await _pickCustomDateTime(context, widget.value.customAt);
                if (date != null) widget.onChanged(RecordReminder(enabled: true, leadMinutes: null, customAt: date));
              } else {
                widget.onChanged(RecordReminder(enabled: true, leadMinutes: minutes));
              }
            },
          ),
          if (widget.value.customAt != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text('Notification: ${_dateTime(widget.value.customAt!)}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            TextButton(onPressed: () => widget.onChanged(RecordReminder(enabled: true, leadMinutes: settings.defaultLeadMinutes)), child: const Text('Use a preferred time instead')),
          ] else
            Padding(padding: const EdgeInsets.only(top: AppSpacing.xs), child: Text('Based on ${widget.targetLabel}. You can choose a custom date and time.', style: const TextStyle(fontSize: 11, color: AppColors.textMuted))),
        ],
      ]),
    );
  }

  Future<DateTime?> _pickCustomDateTime(BuildContext context, DateTime? current) async {
    final now = DateTime.now();
    final initial = current ?? now.add(const Duration(hours: 1));
    final date = await showDatePicker(context: context, initialDate: initial.isBefore(now) ? now : initial, firstDate: now, lastDate: now.add(const Duration(days: 3650)));
    if (date == null || !context.mounted) return null;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(initial));
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  String _leadLabel(int minutes) {
    if (minutes < 60) return '$minutes minutes before';
    final hours = minutes ~/ 60;
    final remaining = minutes % 60;
    if (remaining == 0) return '$hours ${hours == 1 ? "hour" : "hours"} before';
    return '$hours h $remaining min before';
  }

  String _dateTime(DateTime value) => '${value.day}/${value.month}/${value.year} • ${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
}
