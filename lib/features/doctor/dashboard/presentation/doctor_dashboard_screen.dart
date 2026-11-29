import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/services/role_manager.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pawora_card.dart';
import '../../../../core/widgets/section_title.dart';
import '../../data/doctor_store.dart';
import '../../domain/doctor_models.dart';
import '../../presentation/doctor_clinical_screen.dart';
import '../../presentation/doctor_practice_screen.dart';
import '../../presentation/doctor_tools_screen.dart';
import '../../presentation/appointment_form_sheet.dart';
import '../../presentation/patient_detail_screen.dart';
import '../../presentation/patient_form_sheet.dart';

class DoctorDashboardScreen extends StatefulWidget {
  const DoctorDashboardScreen({super.key});
  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  int _tab = 0;
  String _patientQuery = '';
  DateTime _calendarDate = DateTime.now();

  Future<void> _changeRole() async {
    await RoleManager.clearRole();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed('/role-selection');
  }

  Future<void> _addPatient() async {
    final patient = await PatientFormSheet.show(context);
    if (patient != null) DoctorStore.instance.addPatient(patient);
  }

  Future<void> _addAppointment() async {
    final store = DoctorStore.instance;
    if (store.patients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add a patient before scheduling an appointment.')));
      setState(() => _tab = 1);
      return;
    }
    final appointment = await AppointmentFormSheet.show(context, patients: store.patients);
    if (appointment != null) store.addAppointment(appointment);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DoctorStore.instance,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Container(width: 34, height: 34, decoration: const BoxDecoration(
            color: AppColors.primarySoft, shape: BoxShape.circle),
            child: const Icon(LucideIcons.stethoscope, color: AppColors.primary, size: 19)),
          const SizedBox(width: AppSpacing.xs),
          const Text('Pawora'),
        ]),
        actions: [
          IconButton(tooltip: 'Change role', onPressed: _changeRole,
            icon: const Icon(LucideIcons.settings2, color: AppColors.primary)),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: IndexedStack(index: _tab, children: [
        _OverviewTab(onPatients: () => setState(() => _tab = 1),
          onSchedule: () => setState(() => _tab = 2), onAddPatient: _addPatient,
          onAddAppointment: _addAppointment),
        _PatientsTab(query: _patientQuery, onQuery: (v) => setState(() => _patientQuery = v),
          onAdd: _addPatient),
        _ScheduleTab(date: _calendarDate, onDate: (d) => setState(() => _calendarDate = d),
          onAdd: _addAppointment),
        const DoctorClinicalScreen(),
        const DoctorPracticeScreen(),
        const DoctorToolsScreen(),
        const DoctorPracticeScreen(initialSection: 5),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(LucideIcons.house), label: 'Overview'),
          NavigationDestination(icon: Icon(LucideIcons.pawPrint), label: 'Patients'),
          NavigationDestination(icon: Icon(LucideIcons.calendarDays), label: 'Schedule'),
          NavigationDestination(icon: Icon(LucideIcons.fileText), label: 'Clinical'),
          NavigationDestination(icon: Icon(LucideIcons.activity), label: 'Practice'),
          NavigationDestination(icon: Icon(LucideIcons.wrench), label: 'Tools'),
          NavigationDestination(icon: Icon(LucideIcons.userRound), label: 'Profile'),
        ],
      ),
      floatingActionButton: _tab == 1 ? FloatingActionButton.extended(
        onPressed: _addPatient, backgroundColor: AppColors.primary,
        foregroundColor: Colors.white, icon: const Icon(LucideIcons.plus),
        label: const Text('Add patient')) : _tab == 2 ? FloatingActionButton.extended(
        onPressed: _addAppointment, backgroundColor: AppColors.primary,
        foregroundColor: Colors.white, icon: const Icon(LucideIcons.calendarPlus),
        label: const Text('Appointment')) : null,
    ),
  );
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.onPatients, required this.onSchedule,
    required this.onAddPatient, required this.onAddAppointment});
  final VoidCallback onPatients, onSchedule, onAddPatient, onAddAppointment;

  @override
  Widget build(BuildContext context) {
    final store = DoctorStore.instance;
    final today = DateTime.now();
    final todayAppointments = store.appointments.where((a) =>
      a.dateTime.year == today.year && a.dateTime.month == today.month &&
      a.dateTime.day == today.day && a.status == DoctorAppointmentStatus.scheduled).toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    final upcoming = store.appointments.where((a) =>
      a.dateTime.isAfter(today.subtract(const Duration(minutes: 1))) &&
      a.status == DoctorAppointmentStatus.scheduled).toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return ListView(padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 100), children: [
      Text('Good day, Doctor!', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
      const SizedBox(height: 4),
      const Text('A clear view of your practice, all in one place.', style: TextStyle(color: AppColors.textMuted)),
      const SizedBox(height: AppSpacing.lg),
      Row(children: [
        Expanded(child: _MetricCard(icon: LucideIcons.pawPrint, label: 'Patients', value: '${store.patients.length}', tint: AppColors.primarySoft)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: _MetricCard(icon: LucideIcons.calendarCheck, label: 'Today', value: '${todayAppointments.length}', tint: AppColors.secondarySoft)),
      ]),
      const SizedBox(height: AppSpacing.sm),
      Row(children: [
        Expanded(child: _MetricCard(icon: LucideIcons.calendarClock, label: 'Upcoming', value: '${upcoming.length}', tint: const Color(0xFFFFF1D9))),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: _MetricCard(icon: LucideIcons.clipboardList, label: 'Guardians', value: '${store.patients.map((p) => p.ownerName).toSet().length}', tint: const Color(0xFFF3EAFE))),
      ]),
      const SizedBox(height: AppSpacing.xl),
      const SectionTitle(title: 'Quick actions'),
      const SizedBox(height: AppSpacing.sm),
      Row(children: [
        Expanded(child: _ActionCard(icon: LucideIcons.userPlus, title: 'Add patient', onTap: onAddPatient)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: _ActionCard(icon: LucideIcons.calendarPlus, title: 'New visit', onTap: onAddAppointment)),
      ]),
      const SizedBox(height: AppSpacing.xl),
      SectionTitle(title: 'Today’s appointments', actionLabel: 'View schedule', onAction: onSchedule),
      const SizedBox(height: AppSpacing.sm),
      if (todayAppointments.isEmpty)
        const PaworaCard(child: Text('No appointments scheduled for today.', style: TextStyle(color: AppColors.textMuted)))
      else ...todayAppointments.take(4).map((a) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: _AppointmentTile(appointment: a, patient: store.patientById(a.patientId)),
      )),
      const SizedBox(height: AppSpacing.lg),
      SectionTitle(title: 'Recent patients', actionLabel: 'View all', onAction: onPatients),
      const SizedBox(height: AppSpacing.sm),
      if (store.patients.isEmpty)
        const PaworaCard(child: Text('Your patient list is ready. Add your first patient to get started.',
          style: TextStyle(color: AppColors.textMuted, height: 1.4)))
      else ...store.patients.reversed.take(3).map((p) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: _PatientTile(patient: p, onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => PatientDetailScreen(patientId: p.id))),
        ),
      )),
    ]);
  }
}

class _PatientsTab extends StatelessWidget {
  const _PatientsTab({required this.query, required this.onQuery, required this.onAdd});
  final String query;
  final ValueChanged<String> onQuery;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final patients = DoctorStore.instance.patients.where((p) {
      final q = query.toLowerCase();
      return p.name.toLowerCase().contains(q) || p.ownerName.toLowerCase().contains(q) ||
        p.breed.toLowerCase().contains(q) || p.species.label.toLowerCase().contains(q);
    }).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 100), children: [
      Text('Patients', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
      const SizedBox(height: 4),
      const Text('Manage patient profiles and guardian details.', style: TextStyle(color: AppColors.textMuted)),
      const SizedBox(height: AppSpacing.md),
      TextField(onChanged: onQuery, decoration: InputDecoration(
        hintText: 'Search pet, breed or owner', prefixIcon: const Icon(LucideIcons.search, color: AppColors.primary),
        filled: true, fillColor: AppColors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.border)),
      )),
      const SizedBox(height: AppSpacing.md),
      if (patients.isEmpty)
        PaworaCard(child: Column(children: [
          const Icon(LucideIcons.pawPrint, color: AppColors.primary, size: 32),
          const SizedBox(height: AppSpacing.sm),
          Text(query.isEmpty ? 'No patients added yet' : 'No matching patients',
            style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
          const SizedBox(height: 4),
          const Text('Create a patient profile with pet and guardian information.',
            textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: AppSpacing.sm),
          TextButton.icon(onPressed: onAdd, icon: const Icon(LucideIcons.plus), label: const Text('Add patient')),
        ]))
      else ...patients.map((p) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: _PatientTile(patient: p, onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => PatientDetailScreen(patientId: p.id))),
        ),
      )),
    ]);
  }
}

class _ScheduleTab extends StatelessWidget {
  const _ScheduleTab({required this.date, required this.onDate, required this.onAdd});
  final DateTime date;
  final ValueChanged<DateTime> onDate;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final store = DoctorStore.instance;
    final appointments = store.appointments.where((a) =>
      a.dateTime.year == date.year && a.dateTime.month == date.month && a.dateTime.day == date.day)
      .toList()..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    final upcoming = store.appointments.where((a) => a.dateTime.isAfter(DateTime.now()) &&
      a.status == DoctorAppointmentStatus.scheduled).toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return ListView(padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 100), children: [
      Text('Schedule', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
      const SizedBox(height: 4),
      const Text('Review daily visits and upcoming appointments.', style: TextStyle(color: AppColors.textMuted)),
      const SizedBox(height: AppSpacing.md),
      PaworaCard(child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('${_monthName(date.month)} ${date.year}', style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
          Row(children: [
            IconButton(onPressed: () => onDate(DateTime(date.year, date.month - 1, 1)), icon: const Icon(LucideIcons.chevronLeft)),
            IconButton(onPressed: () => onDate(DateTime(date.year, date.month + 1, 1)), icon: const Icon(LucideIcons.chevronRight)),
          ]),
        ]),
        Row(children: List.generate(7, (i) {
          final weekStart = date.subtract(Duration(days: date.weekday - 1));
          final day = DateTime(weekStart.year, weekStart.month, weekStart.day + i);
          final selected = day.year == date.year && day.month == date.month && day.day == date.day;
          return Expanded(child: InkWell(
            onTap: () => onDate(day),
            child: Container(margin: const EdgeInsets.symmetric(horizontal: 2), padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(color: selected ? AppColors.primary : AppColors.surfaceSoft, borderRadius: BorderRadius.circular(12)),
              child: Column(children: [
                Text(['M','T','W','T','F','S','S'][i], style: TextStyle(fontSize: 10, color: selected ? Colors.white : AppColors.textMuted)),
                const SizedBox(height: 5),
                Text('${day.day}', style: TextStyle(fontWeight: FontWeight.w800, color: selected ? Colors.white : AppColors.text)),
              ]),
            ),
          ));
        })),
        const SizedBox(height: AppSpacing.sm),
        Align(alignment: Alignment.centerLeft, child: TextButton.icon(
          onPressed: () async {
            final picked = await showDatePicker(context: context, initialDate: date,
              firstDate: DateTime(2020), lastDate: DateTime(2035));
            if (picked != null) onDate(picked);
          }, icon: const Icon(LucideIcons.calendarDays, size: 17), label: const Text('Choose date'))),
      ])),
      const SizedBox(height: AppSpacing.lg),
      SectionTitle(title: 'Visits on ${date.day}/${date.month}/${date.year}', actionLabel: '${appointments.length}'),
      const SizedBox(height: AppSpacing.sm),
      if (appointments.isEmpty)
        const PaworaCard(child: Text('No visits for this date.', style: TextStyle(color: AppColors.textMuted)))
      else ...appointments.map((a) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: _AppointmentTile(appointment: a, patient: store.patientById(a.patientId), showActions: true),
      )),
      const SizedBox(height: AppSpacing.lg),
      SectionTitle(title: 'Next appointments', actionLabel: '${upcoming.length}'),
      const SizedBox(height: AppSpacing.sm),
      ...upcoming.take(5).map((a) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: _AppointmentTile(appointment: a, patient: store.patientById(a.patientId), showActions: true),
      )),
    ]);
  }

  static String _monthName(int month) => const ['January','February','March','April','May','June','July','August','September','October','November','December'][month - 1];
}

class _AppointmentTile extends StatelessWidget {
  const _AppointmentTile({required this.appointment, required this.patient, this.showActions = false});
  final DoctorAppointment appointment;
  final DoctorPatient? patient;
  final bool showActions;

  @override
  Widget build(BuildContext context) {
    final store = DoctorStore.instance;
    return PaworaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 42, height: 42, decoration: const BoxDecoration(
          color: AppColors.primarySoft, shape: BoxShape.circle),
          child: const Icon(LucideIcons.calendarClock, color: AppColors.primary, size: 20)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(appointment.title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
          Text(patient?.name ?? 'Patient removed', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          Text('${appointment.dateTime.day}/${appointment.dateTime.month}/${appointment.dateTime.year} • ${TimeOfDay.fromDateTime(appointment.dateTime).format(context)}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
        ])),
        _StatusPill(status: appointment.status),
      ]),
      if (showActions) ...[
        const Divider(height: AppSpacing.lg),
        Wrap(spacing: 4, children: [
          TextButton(onPressed: () async {
            final updated = await AppointmentFormSheet.show(context,
              patients: store.patients, appointment: appointment);
            if (updated != null) store.updateAppointment(updated);
          }, child: const Text('Edit')),
          if (appointment.status == DoctorAppointmentStatus.scheduled)
            TextButton(onPressed: () => store.updateAppointment(DoctorAppointment(
              id: appointment.id, patientId: appointment.patientId, title: appointment.title,
              dateTime: appointment.dateTime, durationMinutes: appointment.durationMinutes,
              reason: appointment.reason, notes: appointment.notes,
              status: DoctorAppointmentStatus.completed)), child: const Text('Complete')),
          if (appointment.status == DoctorAppointmentStatus.scheduled)
            TextButton(onPressed: () => store.updateAppointment(DoctorAppointment(
              id: appointment.id, patientId: appointment.patientId, title: appointment.title,
              dateTime: appointment.dateTime, durationMinutes: appointment.durationMinutes,
              reason: appointment.reason, notes: appointment.notes,
              status: DoctorAppointmentStatus.cancelled)), child: const Text('Cancel')),
          TextButton(onPressed: () => store.removeAppointment(appointment.id),
            style: TextButton.styleFrom(foregroundColor: AppColors.error), child: const Text('Delete')),
        ]),
      ],
    ]));
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});
  final DoctorAppointmentStatus status;
  @override
  Widget build(BuildContext context) {
    final color = status == DoctorAppointmentStatus.completed ? AppColors.success :
      status == DoctorAppointmentStatus.cancelled ? AppColors.error : AppColors.primary;
    return Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(color: color.withValues(alpha: .13), borderRadius: BorderRadius.circular(20)),
      child: Text(status.label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: color)));
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.icon, required this.label, required this.value, required this.tint});
  final IconData icon;
  final String label, value;
  final Color tint;
  @override
  Widget build(BuildContext context) => PaworaCard(padding: const EdgeInsets.all(AppSpacing.md),
    child: Row(children: [
      Container(width: 38, height: 38, decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
        child: Icon(icon, color: AppColors.primary, size: 19)),
      const SizedBox(width: AppSpacing.sm),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: AppColors.text)),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
      ])),
    ]));
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.icon, required this.title, required this.onTap});
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(18),
    child: PaworaCard(child: Column(children: [
      Icon(icon, color: AppColors.primary, size: 25),
      const SizedBox(height: AppSpacing.xs),
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
    ])));
}

class _PatientTile extends StatelessWidget {
  const _PatientTile({required this.patient, required this.onTap});
  final DoctorPatient patient;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(18),
    child: PaworaCard(child: Row(children: [
      Container(width: 46, height: 46, decoration: const BoxDecoration(
        color: AppColors.secondarySoft, shape: BoxShape.circle),
        child: const Icon(LucideIcons.pawPrint, color: AppColors.primary, size: 21)),
      const SizedBox(width: AppSpacing.sm),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(patient.name, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
        Text('${patient.species.label} • ${patient.breed.isEmpty ? 'Breed not added' : patient.breed}',
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        Text('Guardian: ${patient.ownerName}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
      ])),
      const Icon(LucideIcons.chevronRight, color: AppColors.textMuted),
    ])));
}

class _DoctorProfileTab extends StatelessWidget {
  const _DoctorProfileTab({required this.onChangeRole});
  final VoidCallback onChangeRole;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
    Text('Practice profile', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
    const SizedBox(height: AppSpacing.md),
    const PaworaCard(child: Row(children: [
      CircleAvatar(radius: 28, backgroundColor: AppColors.primarySoft,
        child: Icon(LucideIcons.stethoscope, color: AppColors.primary, size: 24)),
      SizedBox(width: AppSpacing.md),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Veterinarian', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
        Text('Practice details and professional profile can be configured in a later phase.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12, height: 1.4)),
      ])),
    ])),
    const SizedBox(height: AppSpacing.md),
    ListTile(leading: const Icon(LucideIcons.repeat2, color: AppColors.primary),
      title: const Text('Change role'), trailing: const Icon(LucideIcons.chevronRight), onTap: onChangeRole),
  ]);
}
