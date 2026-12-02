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
    required this.date,
    required this.title,
    required this.subtitle,
    required this.type,
    required this.onOpen,
  });
  final String id;
  final DateTime date;
  final String title;
  final String subtitle;
  final _CalendarEventType type;
  final VoidCallback onOpen;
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
          date: appointment.dateTime,
          title: appointment.title,
          subtitle: '${patient?.name ?? 'Patient'} • ${TimeOfDay.fromDateTime(appointment.dateTime).format(context)}–${TimeOfDay.fromDateTime(appointment.endDateTime).format(context)} • ${appointment.status.label}',
          type: _CalendarEventType.appointment,
          onOpen: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => DoctorAppointmentDetailScreen(appointmentId: appointment.id))),
        ));
      }
      for (final entry in store.clinicalEntries.where((e) => e.kind == ClinicalEntryKind.treatment)) {
        final patient = store.patientById(entry.patientId);
        events.add(_CalendarEvent(
          id: entry.id,
          date: entry.date,
          title: entry.title,
          subtitle: '${patient?.name ?? 'Patient'} • ${TimeOfDay.fromDateTime(entry.date).format(context)}–${TimeOfDay.fromDateTime(entry.endDateTime).format(context)} • Treatment plan',
          type: _CalendarEventType.treatment,
          onOpen: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => DoctorTreatmentDetailScreen(entryId: entry.id))),
        ));
        if (entry.followUpDate != null) {
          events.add(_CalendarEvent(
            id: '${entry.id}-follow-up',
            date: entry.followUpDate!,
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
          date: appointment.dateTime,
          title: appointment.type,
          subtitle: '${pet?.name ?? 'Pet'} • ${TimeOfDay.fromDateTime(appointment.dateTime).format(context)}–${TimeOfDay.fromDateTime(appointment.endDateTime).format(context)} • ${appointment.statusName ?? appointment.status.name}',
          type: _CalendarEventType.appointment,
          onOpen: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => OwnerAppointmentDetailScreen(appointmentId: appointment.id))),
        ));
      }
      for (final treatment in store.treatments) {
        final pet = PetStore.instance.pets.where((p) => p.id == treatment.petId).firstOrNull;
        events.add(_CalendarEvent(
          id: treatment.id,
          date: treatment.startDate,
          title: treatment.name,
          subtitle: '${pet?.name ?? 'Pet'} • ${TimeOfDay.fromDateTime(treatment.startDate).format(context)}–${TimeOfDay.fromDateTime(treatment.endDate).format(context)} • Treatment plan',
          type: _CalendarEventType.treatment,
          onOpen: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => OwnerTreatmentDetailScreen(treatmentId: treatment.id))),
        ));
      }
    }
    events.sort((a, b) => a.date.compareTo(b.date));
    return events;
  }

  String _monthName(int month) => const [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ][month - 1];

  String _dateLabel(DateTime date) => '${_monthName(date.month)} ${date.day}, ${date.year}';
  String _weekday(DateTime date) => const [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  ][date.weekday - 1];

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([
      HealthStore.instance, PetStore.instance, DoctorStore.instance,
    ]),
    builder: (context, _) {
      final events = _events(context);
      final selectedEvents = events.where((e) => _sameDay(e.date, _selectedDate)).toList();
      final weekStart = _weekStart(_selectedDate);
      final weekEnd = weekStart.add(const Duration(days: 7));
      final weekEvents = events.where((e) =>
        !_dateOnly(e.date).isBefore(weekStart) && _dateOnly(e.date).isBefore(weekEnd)).toList();
      final visibleEvents = switch (_view) {
        _CalendarView.day => selectedEvents,
        _CalendarView.week => weekEvents,
        _CalendarView.month => selectedEvents,
      };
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
            if (_view == _CalendarView.month)
              _monthGrid(events)
            else if (_view == _CalendarView.week)
              _weekStrip(events),
            const SizedBox(height: AppSpacing.lg),
            Row(children: [
              Expanded(child: Text(
                _view == _CalendarView.week
                  ? '${_dateLabel(weekStart)} – ${_dateLabel(weekEnd.subtract(const Duration(days: 1)))}'
                  : _dateLabel(_selectedDate),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900))),
              if (_view == _CalendarView.month)
                Text('${selectedEvents.length} scheduled',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ]),
            const SizedBox(height: AppSpacing.sm),
            if (visibleEvents.isEmpty)
              PaworaCard(child: Column(children: [
                const Icon(LucideIcons.calendarDays, color: AppColors.primary, size: 28),
                const SizedBox(height: AppSpacing.sm),
                Text(_view == _CalendarView.week ? 'No items this week' : 'Nothing scheduled for this day',
                  style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
                const SizedBox(height: 3),
                const Text('Appointments and treatment plans will appear here.',
                  textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ]))
            else
              ...visibleEvents.map((event) => _eventTile(event)),
          ],
        ),
      );
    },
  );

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
            child: Text(
              item.name[0].toUpperCase() + item.name.substring(1),
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13,
                color: _view == item ? AppColors.primary : AppColors.textMuted),
            ),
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
        IconButton(onPressed: () => _move(-1), icon: const Icon(LucideIcons.chevronLeft)),
        Expanded(child: Text(label, textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text))),
        IconButton(onPressed: () => _move(1), icon: const Icon(LucideIcons.chevronRight)),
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
    if (day < 1 || day > totalDays) return const SizedBox(height: 43);
    final date = DateTime(_selectedDate.year, _selectedDate.month, day);
    final hasEvents = events.any((e) => _sameDay(e.date, date));
    final isSelected = _sameDay(date, _selectedDate);
    final isToday = _sameDay(date, DateTime.now());
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _selectedDate = date),
      child: Container(
        height: 43,
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : isToday ? AppColors.primarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('$day', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800,
            color: isSelected ? Colors.white : AppColors.text)),
          const SizedBox(height: 3),
          Container(width: 5, height: 5, decoration: BoxDecoration(
            color: hasEvents ? (isSelected ? Colors.white : AppColors.primary) : Colors.transparent,
            shape: BoxShape.circle)),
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
    final count = events.where((e) => _sameDay(e.date, date)).length;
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
          Container(width: 5, height: 5, decoration: BoxDecoration(
            color: count > 0 ? AppColors.primary : Colors.transparent, shape: BoxShape.circle)),
        ]),
      ),
    );
  }

  Widget _eventTile(_CalendarEvent event) {
    final color = event.type == _CalendarEventType.appointment
      ? AppColors.primary : event.type == _CalendarEventType.followUp
        ? AppColors.secondary : const Color(0xFF8B78C6);
    final icon = event.type == _CalendarEventType.appointment
      ? LucideIcons.calendarCheck : event.type == _CalendarEventType.followUp
        ? LucideIcons.calendarClock : LucideIcons.clipboardList;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: InkWell(
        onTap: event.onOpen,
        borderRadius: BorderRadius.circular(16),
        child: PaworaCard(child: Row(children: [
          Container(width: 4, height: 48, decoration: BoxDecoration(
            color: color, borderRadius: BorderRadius.circular(5))),
          const SizedBox(width: AppSpacing.sm),
          Container(width: 38, height: 38, decoration: BoxDecoration(
            color: color.withOpacity(.10), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 19)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(event.title, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
            const SizedBox(height: 3),
            Text(event.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
            if (_view == _CalendarView.week)
              Text('${_weekday(event.date)} • ${event.date.day} ${_monthName(event.date.month)}',
                style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.w700)),
          ])),
          const Icon(LucideIcons.chevronRight, color: AppColors.textMuted, size: 18),
        ])),
      ),
    );
  }
}
