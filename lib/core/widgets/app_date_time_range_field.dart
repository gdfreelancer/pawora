import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../notifications/reminder_settings_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'app_select_field.dart';

class AppDateTimeRangeField extends StatelessWidget {
  const AppDateTimeRangeField({super.key, required this.start, required this.end, required this.onChanged});
  final DateTime start;
  final DateTime end;
  final ValueChanged<DateTimeRange> onChanged;

  int get _duration => end.difference(start).inMinutes > 0 ? end.difference(start).inMinutes : 1;
  String _date(DateTime v) => '${v.day.toString().padLeft(2,'0')}/${v.month.toString().padLeft(2,'0')}/${v.year}';
  String _time(BuildContext c, DateTime v) => TimeOfDay.fromDateTime(v).format(c);

  Future<DateTime?> _pick(BuildContext context, DateTime initial) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final now = DateTime.now();
    final date = await showDatePicker(context: context, initialDate: initial, firstDate: DateTime(2000), lastDate: DateTime(now.year + 15));
    if (date == null || !context.mounted) return null;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(initial));
    if (time == null) return DateTime(date.year,date.month,date.day,initial.hour,initial.minute);
    return DateTime(date.year,date.month,date.day,time.hour,time.minute);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ReminderSettingsStore.instance;
    final durations = [...settings.preferredLeadTimes]..sort();
    final selected = durations.contains(_duration) ? _duration : durations.reduce((a,b) => (a-_duration).abs() <= (b-_duration).abs() ? a : b);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Start date & time', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
      const SizedBox(height: AppSpacing.xs),
      Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: () async { final v=await _pick(context,start); if(v!=null) onChanged(DateTimeRange(start:v,end:v.add(Duration(minutes:_duration)))); }, icon: const Icon(LucideIcons.calendarClock,size:17), label: Text('${_date(start)} • ${_time(context,start)}'))),
      ]),
      const SizedBox(height: AppSpacing.sm),
      AppSelectField<int>(label:'Duration', value:selected, items:durations,
        itemLabel:(minutes)=>'${settings.labelFor(minutes)} (${minutes < 60 ? '$minutes min' : minutes % 60 == 0 ? '${minutes ~/ 60} hr' : '${minutes ~/ 60} hr ${minutes % 60} min'})',
        onChanged:(minutes)=>onChanged(DateTimeRange(start:start,end:start.add(Duration(minutes:minutes))))),
      const SizedBox(height: AppSpacing.sm),
      const Text('End date & time', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
      const SizedBox(height: AppSpacing.xs),
      OutlinedButton.icon(onPressed: () async { final v=await _pick(context,end); if(v!=null && v.isAfter(start)) onChanged(DateTimeRange(start:start,end:v)); },
        icon: const Icon(LucideIcons.calendarCheck,size:17), label: Text('${_date(end)} • ${_time(context,end)}')),
      if (!end.isAfter(start)) const Padding(padding:EdgeInsets.only(top:4),child:Text('End date and time must be after the start.',style:TextStyle(color:AppColors.error,fontSize:12))),
      const Padding(padding:EdgeInsets.only(top:4),child:Text('The end time is calculated automatically. You can also adjust it manually.',style:TextStyle(color:AppColors.textMuted,fontSize:11))),
    ]);
  }
}
