import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/primary_button.dart';
import '../domain/doctor_models.dart';

class PatientFormSheet extends StatefulWidget {
  const PatientFormSheet({super.key, this.patient});
  final DoctorPatient? patient;

  static Future<DoctorPatient?> show(BuildContext context, {DoctorPatient? patient}) =>
      AppBottomSheet.show<DoctorPatient>(
        context: context,
        builder: (_) => PatientFormSheet(patient: patient),
      );

  @override
  State<PatientFormSheet> createState() => _PatientFormSheetState();
}

class _PatientFormSheetState extends State<PatientFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _breed;
  late final TextEditingController _owner;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _weight;
  late final TextEditingController _microchip;
  late final TextEditingController _allergies;
  late final TextEditingController _notes;
  late final TextEditingController _emergencyName;
  late final TextEditingController _emergencyPhone;
  PatientSpecies _species = PatientSpecies.dog;
  String _gender = 'Not specified';
  DateTime? _dob;

  @override
  void initState() {
    super.initState();
    final p = widget.patient;
    _name = TextEditingController(text: p?.name ?? '');
    _breed = TextEditingController(text: p?.breed ?? '');
    _owner = TextEditingController(text: p?.ownerName ?? '');
    _phone = TextEditingController(text: p?.ownerPhone ?? '');
    _email = TextEditingController(text: p?.ownerEmail ?? '');
    _weight = TextEditingController(text: p?.weightKg?.toString() ?? '');
    _microchip = TextEditingController(text: p?.microchip ?? '');
    _allergies = TextEditingController(text: p?.allergies ?? '');
    _notes = TextEditingController(text: p?.medicalNotes ?? '');
    _emergencyName = TextEditingController(text: p?.emergencyContact ?? '');
    _emergencyPhone = TextEditingController(text: p?.emergencyPhone ?? '');
    _species = p?.species ?? PatientSpecies.dog;
    _gender = p?.gender.isNotEmpty == true ? p!.gender : 'Not specified';
    _dob = p?.dateOfBirth;
  }

  @override
  void dispose() {
    for (final c in [_name, _breed, _owner, _phone, _email, _weight, _microchip,
      _allergies, _notes, _emergencyName, _emergencyPhone]) {
      c.dispose();
    }
    super.dispose();
  }

  InputDecoration _decoration(String label, {String? hint}) => InputDecoration(
    labelText: label, hintText: hint, filled: true,
    fillColor: AppColors.surfaceSoft,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
  );

  Widget _field(TextEditingController c, String label, {TextInputType? keyboard, int lines = 1, bool required = false}) =>
      Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: TextFormField(
        controller: c, keyboardType: keyboard, maxLines: lines, decoration: _decoration(label),
        validator: required ? (v) => v == null || v.trim().isEmpty ? 'Required' : null : null,
      ));

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final value = await showDatePicker(context: context,
      initialDate: _dob ?? DateTime(now.year - 1, now.month, now.day),
      firstDate: DateTime(1980), lastDate: now);
    if (value != null) setState(() => _dob = value);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final old = widget.patient;
    final patient = DoctorPatient(
      id: old?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim(), species: _species, breed: _breed.text.trim(),
      gender: _gender, dateOfBirth: _dob,
      weightKg: double.tryParse(_weight.text.trim()), microchip: _microchip.text.trim(),
      allergies: _allergies.text.trim(), medicalNotes: _notes.text.trim(),
      ownerName: _owner.text.trim(), ownerPhone: _phone.text.trim(),
      ownerEmail: _email.text.trim(), emergencyContact: _emergencyName.text.trim(),
      emergencyPhone: _emergencyPhone.text.trim(),
    );
    Navigator.pop(context, patient);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg,
      MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg),
    child: Form(key: _formKey, child: SingleChildScrollView(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(
          color: AppColors.border, borderRadius: BorderRadius.circular(9)))),
        const SizedBox(height: AppSpacing.md),
        Text(widget.patient == null ? 'Add patient' : 'Edit patient',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: AppSpacing.md),
        _field(_name, 'Pet name', required: true),
        DropdownButtonFormField<PatientSpecies>(
          value: _species, decoration: _decoration('Species'),
          items: PatientSpecies.values.map((s) => DropdownMenuItem(value: s, child: Text(s.label))).toList(),
          onChanged: (v) { if (v != null) setState(() => _species = v); },
        ),
        const SizedBox(height: AppSpacing.sm),
        _field(_breed, 'Breed'),
        DropdownButtonFormField<String>(
          value: _gender, decoration: _decoration('Gender'),
          items: const ['Not specified', 'Male', 'Female'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
          onChanged: (v) { if (v != null) setState(() => _gender = v); },
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(onPressed: _pickDob,
          icon: const Icon(LucideIcons.calendarDays, size: 18),
          label: Text(_dob == null ? 'Add date of birth' : 'Born: ${_dob!.day}/${_dob!.month}/${_dob!.year}')),
        _field(_weight, 'Weight (kg)', keyboard: const TextInputType.numberWithOptions(decimal: true)),
        _field(_microchip, 'Microchip / patient reference'),
        const Divider(height: AppSpacing.xl),
        Text('Owner / guardian', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: AppSpacing.sm),
        _field(_owner, 'Owner name', required: true),
        _field(_phone, 'Phone number', keyboard: TextInputType.phone),
        _field(_email, 'Email', keyboard: TextInputType.emailAddress),
        _field(_emergencyName, 'Emergency contact name'),
        _field(_emergencyPhone, 'Emergency contact phone', keyboard: TextInputType.phone),
        const Divider(height: AppSpacing.xl),
        Text('Clinical overview', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: AppSpacing.sm),
        _field(_allergies, 'Known allergies / sensitivities', lines: 2),
        _field(_notes, 'Medical notes', lines: 3),
        PrimaryButton(label: widget.patient == null ? 'Save patient' : 'Save changes',
          leading: const Icon(LucideIcons.check, size: 18), onPressed: _save),
      ],
    ))),
  );
}
