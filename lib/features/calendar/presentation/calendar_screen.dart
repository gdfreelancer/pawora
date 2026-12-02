import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/pawora_card.dart';
import '../../owner/health/data/health_store.dart';
import '../../owner/health/domain/health_models.dart';
import '../../owner/health/presentation/health_record_detail_screens.dart';
import '../../owner/health/presentation/appointments_screen.dart';
import '../../owner/pets/data/pet_store.dart';
import '../../doctor/data/doctor_store.dart';
import '../../doctor/domain/doctor_models.dart';
import '../../doctor/domain/clinical_models.dart';
import '../../doctor/presentation/doctor_record_detail_screens.dart';

enum _CalendarView { day, week, month }
enum _CalendarEventType { appointment, treatment, followUp }

class _CalendarEvent {
  const _CalendarEvent({
    required this.id,
    required this.start,
    required this.end,
    required this.title,
    required this.subtitle,
    required this.type,
    required this.onOpen,
  });

  final String id;
  final DateTime start;
  final DateTime end;
  final String title;
  final String subtitle;
  final _CalendarEventType type;
  final VoidCallback onOpen;

  bool occursOn(DateTime date) {
    final dayStart = DateTime(date.year, date.month, date.day);
    final startDay = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day);
    // Treatment end dates are inclusive; this also handles legacy date-only
    // values stored at midnight.
    return !dayStart.isBefore(startDay) && !dayStart.isAfter(endDay);
  }

  bool startsOn(DateTime date) =>
      start.year == date.year && start.month == date.month && start.day == date.day;

  bool endsOn(DateTime date) =>
      end.year == date.year && end.month == date.month && end.day == date.day;

  bool get spansMultipleDays =>
      start.year != end.year || start.month != end.month || start.day != end.day;
}

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.isDoctor});
  final bool isDoctor;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDate = DateTime.now();
  _CalendarView _view = _CalendarView.month;

  DateTime _dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  DateTime _weekStart(DateTime value) =>
      _dateOnly(value).subtract(Duration(days: value.weekday - DateTime.monday));

  void _move(int amount) {
    setState(() {
      _selectedDate = switch (_view) {
        _CalendarView.day => _selectedDate.add(Duration(days: amount)),
        _CalendarView.week => _selectedDate.add(Duration(days: 7 * amount)),
        _CalendarView.month => DateTime(_selectedDate.year, _selectedDate.month + amount, 1),
      };
    });
  }

  Future<void> _addOwnerAppointment() async {
    final appointment = await showOwnerAppointmentForm(context);
    if (appointment != null) HealthStore.instance.addAppointment(appointment);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  List<_CalendarEvent> _events(BuildContext context) {
    final events = <_CalendarEvent>[];
    if (widget.isDoctor) {
      final store = DoctorStore.instance;
      for (final appointment in store.appointments) {
        final patient = store.patientById(appointment.patientId);
        events.add(_CalendarEvent(
          id: appointment.id,
          start: appointment.dateTime,
          end: appointment.endDateTime,
          title: appointment.title,
          subtitle: '${patient?.name ?? 'Patient'} • ${appointment.status.label}',
          type: _CalendarEventType.appointment,
          onOpen: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => DoctorAppointmentDetailScreen(appointmentId: appointment.id))),
        ));
      }
      for (final entry in store.clinicalEntries.where((e) => e.kind == ClinicalEntryKind.treatment)) {
        final patient = store.patientById(entry.patientId);
        events.add(_CalendarEvent(
          id: entry.id,
          start: entry.date,
          end: entry.endDateTime,
          title: entry.title,
          subtitle: '${patient?.name ?? 'Patient'} • Treatment plan',
          type: _CalendarEventType.treatment,
          onOpen: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => DoctorTreatmentDetailScreen(entryId: entry.id))),
        ));
        if (entry.followUpDate != null) {
          final followUp = entry.followUpDate!;
          events.add(_CalendarEvent(
            id: '${entry.id}-follow-up',
            start: followUp,
            end: followUp.add(const Duration(minutes: 1)),
            title: 'Follow-up: ${entry.title}',
            subtitle: '${patient?.name ?? 'Patient'} • Treatment follow-up',
            type: _CalendarEventType.followUp,
            onOpen: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => DoctorTreatmentDetailScreen(entryId: entry.id))),
          ));
        }
      }
    } else {
      final store = HealthStore.instance;
      for (final appointment in store.appointments) {
        final pet = PetStore.instance.pets.where((p) => p.id == appointment.petId).firstOrNull;
        events.add(_CalendarEvent(
          id: appointment.id,
          start: appointment.dateTime,
          end: appointment.endDateTime,
          title: appointment.type,
          subtitle: '${pet?.name ?? 'Pet'} • ${appointment.statusName ?? appointment.status.name}',
          type: _CalendarEventType.appointment,
          onOpen: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => OwnerAppointmentDetailScreen(appointmentId: appointment.id))),
        ));
      }
      for (final treatment in store.treatments) {
        final pet = PetStore.instance.pets.where((p) => p.id == treatment.petId).firstOrNull;
        events.add(_CalendarEvent(
          id: treatment.id,
          start: treatment.startDate,
          end: treatment.endDate,
          title: treatment.name,
          subtitle: '${pet?.name ?? 'Pet'} • Treatment plan',
          type: _CalendarEventType.treatment,
          onOpen: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => OwnerTreatmentDetailScreen(treatmentId: treatment.id))),
        ));
      }
    }
    events.sort((a, b) => a.start.compareTo(b.start));
    return events;
  }

  String _monthName(int month) => const [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ][month - 1];

  String _dateLabel(DateTime date) => '${_monthName(date.month)} ${date.day}, ${date.year}';

  String _shortDate(DateTime date) => '${_weekday(date)}, ${date.day} ${_monthName(date.month)}';

  String _weekday(DateTime date) => const [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  ][date.weekday - 1];

  String _timeLabel(BuildContext context, DateTime value) =>
      TimeOfDay.fromDateTime(value).format(context);

  String _eventTimeLabel(BuildContext context, _CalendarEvent event, DateTime day) {
    final endHasNoTime = event.end.hour == 0 && event.end.minute == 0;
    if (!event.startsOn(day)) {
      if (!event.endsOn(day)) return 'Continues all day';
      return endHasNoTime ? 'Continues • Ends today' : 'Continues • Ends ${_timeLabel(context, event.end)}';
    }
    if (event.spansMultipleDays) {
      return 'Starts ${_timeLabel(context, event.start)} • Continues';
    }
    if (endHasNoTime) return 'Starts ${_timeLabel(context, event.start)} • Ends today';
    return '${_timeLabel(context, event.start)} – ${_timeLabel(context, event.end)}';
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([
      HealthStore.instance, PetStore.instance, DoctorStore.instance,
    ]),
    builder: (context, _) {
      final events = _events(context);
      final selectedEvents = events.where((e) => e.occursOn(_selectedDate)).toList();
      final weekStart = _weekStart(_selectedDate);
      final weekDays = List.generate(7, (i) => weekStart.add(Duration(days: i)));
      final weekEvents = events.where((e) => weekDays.any(e.occursOn)).toList();
      final monthStart = DateTime(_selectedDate.year, _selectedDate.month, 1);
      final nextMonth = DateTime(_selectedDate.year, _selectedDate.month + 1, 1);
      final monthEvents = events.where((event) {
        final eventStart = _dateOnly(event.start);
        final eventEnd = _dateOnly(event.end);
        return eventStart.isBefore(nextMonth) && !eventEnd.isBefore(monthStart);
      }).toList();

      return Scaffold(
        appBar: AppBar(
          title: const Text('Calendar'),
          actions: [
            IconButton(tooltip: 'Choose date', onPressed: _pickDate,
              icon: const Icon(LucideIcons.calendarDays, color: AppColors.primary)),
            IconButton(tooltip: 'Go to today', onPressed: () => setState(() => _selectedDate = DateTime.now()),
              icon: const Icon(LucideIcons.calendarCheck, color: AppColors.primary)),
            const SizedBox(width: AppSpacing.xs),
          ],
        ),
        floatingActionButton: widget.isDoctor ? null : FloatingActionButton.extended(
          onPressed: _addOwnerAppointment,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(LucideIcons.calendarPlus),
          label: const Text('Book appointment'),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 110),
          children: [
            Row(children: [
              Expanded(child: Text('Your schedule',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900))),
              Text('${events.length} items', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ]),
            const SizedBox(height: 4),
            Text(widget.isDoctor
              ? 'Appointments and treatment plans for your patients.'
              : 'Appointments and treatment plans for your pets.',
              style: const TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: AppSpacing.md),
            _viewSelector(),
            const SizedBox(height: AppSpacing.md),
            _dateNavigation(),
            const SizedBox(height: AppSpacing.md),
            if (_view == _CalendarView.month) ...[
              _monthGrid(monthEvents),
              const SizedBox(height: AppSpacing.lg),
              _sectionHeading(_dateLabel(_selectedDate), selectedEvents.length),
              const SizedBox(height: AppSpacing.sm),
              if (selectedEvents.isEmpty)
                _emptyState('Nothing scheduled for this day')
              else
                ...selectedEvents.map((event) => _eventTile(event, _selectedDate)),
            ] else if (_view == _CalendarView.day) ...[
              _sectionHeading(_dateLabel(_selectedDate), selectedEvents.length),
              const SizedBox(height: AppSpacing.sm),
              _dayTimeline(selectedEvents, _selectedDate),
            ] else ...[
              _weekStrip(weekEvents),
              const SizedBox(height: AppSpacing.md),
              _sectionHeading(
                '${_dateLabel(weekStart)} – ${_dateLabel(weekStart.add(const Duration(days: 6)))}',
                weekEvents.length,
              ),
              const SizedBox(height: AppSpacing.sm),
              ...weekDays.map((day) {
                final dayEvents = weekEvents.where((event) => event.occursOn(day)).toList();
                return _weekDayAgenda(day, dayEvents);
              }),
            ],
            const SizedBox(height: AppSpacing.xl),
            _legend(),
          ],
        ),
      );
    },
  );

  Widget _sectionHeading(String label, int count) => Row(children: [
    Expanded(child: Text(label,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900))),
    Text('$count scheduled', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
  ]);

  Widget _viewSelector() => Row(children: [
    for (final item in _CalendarView.values)
      Expanded(child: Padding(
        padding: EdgeInsets.only(right: item == _CalendarView.month ? 0 : AppSpacing.xs),
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: () => setState(() => _view = item),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: _view == item ? AppColors.primarySoft : AppColors.surface,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: _view == item ? AppColors.primary : AppColors.border),
            ),
            child: Text(item.name[0].toUpperCase() + item.name.substring(1),
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13,
                color: _view == item ? AppColors.primary : AppColors.textMuted)),
          ),
        ),
      )),
  ]);

  Widget _dateNavigation() {
    final label = switch (_view) {
      _CalendarView.day => _dateLabel(_selectedDate),
      _CalendarView.week => 'Week of ${_dateLabel(_weekStart(_selectedDate))}',
      _CalendarView.month => '${_monthName(_selectedDate.month)} ${_selectedDate.year}',
    };
    return PaworaCard(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 5),
      child: Row(children: [
        IconButton(tooltip: 'Previous', onPressed: () => _move(-1), icon: const Icon(LucideIcons.chevronLeft)),
        Expanded(child: Text(label, textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text))),
        IconButton(tooltip: 'Next', onPressed: () => _move(1), icon: const Icon(LucideIcons.chevronRight)),
      ]));
  }

  Widget _monthGrid(List<_CalendarEvent> events) {
    final first = DateTime(_selectedDate.year, _selectedDate.month, 1);
    final days = DateTime(_selectedDate.year, _selectedDate.month + 1, 0).day;
    final offset = first.weekday - 1;
    final cells = ((offset + days + 6) ~/ 7) * 7;
    return PaworaCard(padding: const EdgeInsets.all(AppSpacing.sm), child: Column(children: [
      Row(children: [
        for (final day in ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
          Expanded(child: Center(child: Text(day,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textMuted)))),
      ]),
      const SizedBox(height: AppSpacing.sm),
      for (var row = 0; row < cells ~/ 7; row++)
        Padding(padding: const EdgeInsets.only(bottom: 5), child: Row(children: [
          for (var col = 0; col < 7; col++)
            Expanded(child: _monthDayCell(row * 7 + col - offset + 1, days, events)),
        ])),
    ]));
  }

  Widget _monthDayCell(int day, int totalDays, List<_CalendarEvent> events) {
    if (day < 1 || day > totalDays) return const SizedBox(height: 48);
    final date = DateTime(_selectedDate.year, _selectedDate.month, day);
    final dayEvents = events.where((event) => event.occursOn(date)).toList();
    final isSelected = _sameDay(date, _selectedDate);
    final isToday = _sameDay(date, DateTime.now());
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _selectedDate = date),
      child: Container(
        height: 48,
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : isToday ? AppColors.primarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('$day', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800,
            color: isSelected ? Colors.white : AppColors.text)),
          const SizedBox(height: 3),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (final event in dayEvents.take(3))
              Container(width: 4, height: 4, margin: const EdgeInsets.symmetric(horizontal: 1),
                decoration: BoxDecoration(color: isSelected ? Colors.white : _eventColor(event.type), shape: BoxShape.circle)),
            if (dayEvents.length > 3)
              Text('+', style: TextStyle(fontSize: 8, color: isSelected ? Colors.white : AppColors.primary)),
          ]),
        ]),
      ),
    );
  }

  Widget _weekStrip(List<_CalendarEvent> events) {
    final start = _weekStart(_selectedDate);
    return Row(children: [
      for (var i = 0; i < 7; i++)
        Expanded(child: _weekDayCell(start.add(Duration(days: i)), events)),
    ]);
  }

  Widget _weekDayCell(DateTime date, List<_CalendarEvent> events) {
    final selected = _sameDay(date, _selectedDate);
    final count = events.where((event) => event.occursOn(date)).length;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _selectedDate = date),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 2),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppColors.primary : Colors.transparent),
        ),
        child: Column(children: [
          Text(_weekday(date), style: const TextStyle(fontSize: 10, color: AppColors.textMuted, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('${date.day}', style: TextStyle(fontWeight: FontWeight.w900,
            color: selected ? AppColors.primary : AppColors.text)),
          const SizedBox(height: 5),
          Text(count == 0 ? ' ' : '$count',
            style: const TextStyle(fontSize: 9, color: AppColors.primary, fontWeight: FontWeight.w800)),
        ]),
      ),
    );
  }

  Widget _dayTimeline(List<_CalendarEvent> events, DateTime day) {
    final continuing = events.where((event) => !event.startsOn(day)).toList();
    final byHour = <int, List<_CalendarEvent>>{};
    for (final event in events.where((event) => event.startsOn(day))) {
      byHour.putIfAbsent(event.start.hour, () => []).add(event);
    }
    if (events.isEmpty) return _emptyState('Nothing scheduled for this day');

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (continuing.isNotEmpty) ...[
        _timelineGroupLabel('Continuing / all-day'),
        ...continuing.map((event) => _eventTile(event, day)),
        const SizedBox(height: AppSpacing.sm),
      ],
      for (var hour = 0; hour < 24; hour++)
        _hourRow(hour, byHour[hour] ?? const <_CalendarEvent>[], day),
    ]);
  }

  Widget _hourRow(int hour, List<_CalendarEvent> events, DateTime day) {
    final time = TimeOfDay(hour: hour, minute: 0).format(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 66, child: Padding(
          padding: const EdgeInsets.only(top: 9),
          child: Text(time, style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w700)),
        )),
        Expanded(child: Column(children: [
          if (events.isEmpty)
            Container(height: 1, margin: const EdgeInsets.only(top: 17), color: AppColors.border)
          else
            ...events.map((event) => _eventTile(event, day)),
        ])),
      ]),
    );
  }

  Widget _weekDayAgenda(DateTime day, List<_CalendarEvent> events) {
    final isToday = _sameDay(day, DateTime.now());
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        InkWell(
          onTap: () => setState(() { _selectedDate = day; _view = _CalendarView.day; }),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(children: [
              Expanded(child: Text('${_weekday(day)}, ${_dateLabel(day)}',
                style: TextStyle(fontWeight: FontWeight.w900, color: isToday ? AppColors.primary : AppColors.text))),
              Text('${events.length} events', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              const Icon(LucideIcons.chevronRight, size: 16, color: AppColors.textMuted),
            ]),
          ),
        ),
        if (events.isEmpty)
          Padding(padding: const EdgeInsets.only(left: AppSpacing.sm, bottom: AppSpacing.xs),
            child: Text('No events', style: TextStyle(fontSize: 11, color: AppColors.textMuted)))
        else
          ...events.map((event) => _eventTile(event, day)),
        const Divider(height: 1, color: AppColors.border),
      ]),
    );
  }

  Widget _eventTile(_CalendarEvent event, DateTime day) {
    final color = _eventColor(event.type);
    final icon = event.type == _CalendarEventType.appointment
      ? LucideIcons.calendarCheck : event.type == _CalendarEventType.followUp
        ? LucideIcons.calendarClock : LucideIcons.clipboardList;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: InkWell(
        onTap: event.onOpen,
        borderRadius: BorderRadius.circular(14),
        child: PaworaCard(padding: const EdgeInsets.all(AppSpacing.sm), child: Row(children: [
          Container(width: 4, height: 48, decoration: BoxDecoration(
            color: color, borderRadius: BorderRadius.circular(5))),
          const SizedBox(width: AppSpacing.sm),
          Container(width: 36, height: 36, decoration: BoxDecoration(
            color: color.withOpacity(.10), borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, color: color, size: 18)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(event.title, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
            const SizedBox(height: 3),
            Text(event.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
            const SizedBox(height: 3),
            Text(_eventTimeLabel(context, event, day),
              style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w800)),
          ])),
          const Icon(LucideIcons.chevronRight, color: AppColors.textMuted, size: 17),
        ])),
      ),
    );
  }

  Widget _timelineGroupLabel(String label) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
    child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w800)),
  );

  Widget _emptyState(String message) => PaworaCard(child: Column(children: [
    const Icon(LucideIcons.calendarDays, color: AppColors.primary, size: 28),
    const SizedBox(height: AppSpacing.sm),
    Text(message, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
    const SizedBox(height: 3),
    const Text('Appointments and treatment plans will appear here.',
      textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
  ]));

  Color _eventColor(_CalendarEventType type) => switch (type) {
    _CalendarEventType.appointment => AppColors.primary,
    _CalendarEventType.treatment => const Color(0xFF8B78C6),
    _CalendarEventType.followUp => AppColors.secondary,
  };

  Widget _legend() => Wrap(spacing: AppSpacing.md, runSpacing: AppSpacing.xs, children: [
    _legendItem(AppColors.primary, 'Appointments'),
    _legendItem(const Color(0xFF8B78C6), 'Treatment plans'),
    _legendItem(AppColors.secondary, 'Follow-ups'),
  ]);

  Widget _legendItem(Color color, String label) => Row(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
    const SizedBox(width: 5),
    Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
  ]);
}
