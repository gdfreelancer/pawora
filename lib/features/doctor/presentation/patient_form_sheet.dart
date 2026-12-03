import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/app_select_field.dart';
import '../../../core/widgets/app_date_field.dart';
import '../domain/doctor_models.dart';
import '../data/doctor_store.dart';
import '../../../core/data/pet_attribute_catalog_store.dart';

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
  late final TextEditingController _color;
  late final TextEditingController _owner;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _weight;
  late final TextEditingController _microchip;
  late final TextEditingController _allergies;
  late final TextEditingController _notes;
  late final TextEditingController _generalNotes;
  late final TextEditingController _emergencyName;
  late final TextEditingController _emergencyPhone;
  PatientSpecies _species = PatientSpecies.dog;
  String _speciesName = 'Dog';
  String _gender = 'Not specified';
  DateTime? _dob;

  @override
  void initState() {
    super.initState();
    PetAttributeCatalogStore.instance.addListener(_refreshOptions);
    final p = widget.patient;
    _name = TextEditingController(text: p?.name ?? '');
    _breed = TextEditingController(text: p?.breed ?? '');
    _color = TextEditingController(text: p?.color ?? '');
    _owner = TextEditingController(text: p?.ownerName ?? '');
    _phone = TextEditingController(text: p?.ownerPhone ?? '');
    _email = TextEditingController(text: p?.ownerEmail ?? '');
    _weight = TextEditingController(text: p?.weightKg?.toString() ?? '');
    _microchip = TextEditingController(text: p?.microchip ?? '');
    _allergies = TextEditingController(text: p?.allergies ?? '');
    _notes = TextEditingController(text: p?.medicalNotes ?? '');
    _generalNotes = TextEditingController(text: p?.notes ?? '');
    _emergencyName = TextEditingController(text: p?.emergencyContact ?? '');
    _emergencyPhone = TextEditingController(text: p?.emergencyPhone ?? '');
    _species = p?.species ?? PatientSpecies.dog;
    _speciesName = p?.speciesName ?? p?.species.label ?? 'Dog';
    _gender = p?.gender.isNotEmpty == true ? p!.gender : 'Not specified';
    _dob = p?.dateOfBirth;
  }

  void _refreshOptions() { if (mounted) setState(() {}); }

  @override
  void dispose() {
    PetAttributeCatalogStore.instance.removeListener(_refreshOptions);
    for (final c in [_name, _breed, _color, _owner, _phone, _email, _weight, _microchip,
      _allergies, _notes, _generalNotes, _emergencyName, _emergencyPhone]) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> _options(PetAttributeKind kind, String current) {
    final values = PetAttributeCatalogStore.instance.options(kind);
    return current.isNotEmpty && !values.contains(current) ? [...values, current] : values;
  }

  InputDecoration _decoration(String label, {String? hint}) => InputDecoration(
    labelText: label, hintText: hint, filled: true,
    fillColor: AppColors.surfaceSoft,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
  );

  Widget _field(TextEditingController c, String label, {TextInputType? keyboard, int lines = 1, bool required = false}) =>
      Padding(padding: const EdgeInsets.only(bottom: AppSpacing.md), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(left: 2, bottom: AppSpacing.xs),
            child: Text(label, style: const TextStyle(color: AppColors.text, fontSize: 13, fontWeight: FontWeight.w800))),
          TextFormField(controller: c, keyboardType: keyboard, maxLines: lines,
            decoration: InputDecoration(hintText: 'Enter ${label.toLowerCase()}'),
            validator: required ? (v) => v == null || v.trim().isEmpty ? 'Required' : null : null),
        ],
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
    final weightText = _weight.text.trim();
    final weight = weightText.isEmpty ? null : double.tryParse(weightText);
    if (weightText.isNotEmpty && (weight == null || !weight.isFinite || weight <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid weight greater than zero.')));
      return;
    }
    final microchip = _microchip.text.trim().toLowerCase();
    if (microchip.isNotEmpty && DoctorStore.instance.patients.any((item) =>
        item.id != widget.patient?.id && item.microchip.trim().toLowerCase() == microchip)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('This microchip number is already assigned to another patient.')));
      return;
    }
    final old = widget.patient;
    final patient = DoctorPatient(
      id: old?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim(), species: _species, speciesName: _speciesName, breed: _breed.text.trim(), color: _color.text.trim(),
      gender: _gender, dateOfBirth: _dob,
      weightKg: weight, microchip: _microchip.text.trim(),
      allergies: _allergies.text.trim(), medicalNotes: _notes.text.trim(), notes: _generalNotes.text.trim(),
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
        Text(widget.patient == null ? 'Add patient' : 'Edit patient',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: AppSpacing.md),
        _field(_name, 'Pet name', required: true),
        AppSelectField<String>(label: 'Species', value: _speciesName, items: _options(PetAttributeKind.species, _speciesName), itemLabel: (v) => v, onChanged: (v) => setState(() { _speciesName = v; _species = patientSpeciesFromLabel(v); })),
        const SizedBox(height: AppSpacing.sm),
        AppSelectField<String>(label: 'Breed', value: _breed.text.isEmpty ? 'Select breed' : _breed.text, items: ['Select breed', ..._options(PetAttributeKind.breed, _breed.text)], itemLabel: (v) => v, onChanged: (v) => setState(() => _breed.text = v == 'Select breed' ? '' : v)),
        const SizedBox(height: AppSpacing.sm),
        AppSelectField<String>(label: 'Sex', value: _gender, items: _options(PetAttributeKind.sex, _gender), itemLabel: (v) => v, onChanged: (v) => setState(() => _gender = v)),
        const SizedBox(height: AppSpacing.sm),
        AppDateField(label: 'Date of birth', value: _dob, firstDate: DateTime(1980), lastDate: DateTime.now(), onChanged: (v) => setState(() => _dob = v)),
        AppSelectField<String>(label: 'Color', value: _color.text.isEmpty ? 'Select color' : _color.text, items: ['Select color', ..._options(PetAttributeKind.color, _color.text)], itemLabel: (v) => v, onChanged: (v) => setState(() => _color.text = v == 'Select color' ? '' : v)),
        const SizedBox(height: AppSpacing.sm),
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
        _field(_generalNotes, 'Notes', lines: 3),
        PrimaryButton(label: widget.patient == null ? 'Save patient' : 'Save changes',
          leading: const Icon(LucideIcons.check, size: 18), onPressed: _save),
      ],
    ))),
  );
}
