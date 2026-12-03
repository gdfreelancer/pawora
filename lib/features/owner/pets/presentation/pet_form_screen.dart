import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/app_select_field.dart';
import '../../../../core/widgets/app_date_field.dart';
import '../domain/pet.dart';
import '../../../../core/data/pet_attribute_catalog_store.dart';

class PetFormScreen extends StatefulWidget {
  const PetFormScreen({super.key, this.pet});
  final Pet? pet;
  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name, _breed, _weight, _color, _microchip, _notes, _allergies, _conditions;
  late PetSpecies _species;
  late String _speciesName;
  late String _gender;
  late PetLifecycleStatus _status;
  DateTime? _dob;
  String? _imagePath;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    PetAttributeCatalogStore.instance.addListener(_refreshOptions);
    final pet = widget.pet;
    _name = TextEditingController(text: pet?.name ?? '');
    _breed = TextEditingController(text: pet?.breed ?? '');
    _weight = TextEditingController(text: pet?.weightKg?.toString() ?? '');
    _color = TextEditingController(text: pet?.color ?? '');
    _microchip = TextEditingController(text: pet?.microchip ?? '');
    _notes = TextEditingController(text: pet?.notes ?? '');
    _allergies = TextEditingController(text: pet?.allergies ?? '');
    _conditions = TextEditingController(text: pet?.chronicConditions ?? '');
    _status = pet?.status ?? PetLifecycleStatus.active;
    _species = pet?.species ?? PetSpecies.dog;
    _speciesName = pet?.speciesName ?? pet?.species.label ?? 'Dog';
    _gender = pet?.gender ?? 'Not specified';
    _dob = pet?.dateOfBirth;
    _imagePath = pet?.imagePath;
  }

  void _refreshOptions() { if (mounted) setState(() {}); }

  @override
  void dispose() {
    PetAttributeCatalogStore.instance.removeListener(_refreshOptions);
    _name.dispose(); _breed.dispose(); _weight.dispose();
    _color.dispose(); _microchip.dispose(); _notes.dispose(); _allergies.dispose(); _conditions.dispose();
    super.dispose();
  }

  List<String> _options(PetAttributeKind kind, String current) {
    final values = PetAttributeCatalogStore.instance.options(kind);
    return values.contains(current) ? values : [...values, current];
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 82, maxWidth: 1200);
    if (picked != null && mounted) setState(() => _imagePath = picked.path);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(context: context, initialDate: _dob ?? now,
      firstDate: DateTime(now.year - 35), lastDate: now);
    if (picked != null) setState(() => _dob = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    Navigator.of(context).pop(Pet(
      id: widget.pet?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim(), species: _species, speciesName: _speciesName, breed: _breed.text.trim(),
      gender: _gender, dateOfBirth: _dob, weightKg: double.tryParse(_weight.text.trim()),
      color: _color.text.trim(), microchip: _microchip.text.trim(),
      notes: _notes.text.trim(), imagePath: _imagePath,
      allergies: _allergies.text.trim(), chronicConditions: _conditions.text.trim(), status: _status,
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.pet == null ? 'Add a pet' : 'Edit pet'),
      leading: IconButton(onPressed: () => Navigator.pop(context),
        icon: const Icon(LucideIcons.arrowLeft, color: AppColors.primary))),
    body: Form(key: _formKey, child: ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xxl),
      children: [
        Center(child: InkWell(onTap: _pickPhoto, borderRadius: BorderRadius.circular(70),
          child: Stack(alignment: Alignment.bottomRight, children: [
            Container(width: 116, height: 116, padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
              child: ClipOval(child: _imagePath != null
                ? Image.file(File(_imagePath!), fit: BoxFit.cover, width: 116, height: 116)
                : SvgPicture.asset(_species.asset, fit: BoxFit.contain))),
            Container(width: 34, height: 34,
              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              child: const Icon(LucideIcons.camera, color: Colors.white, size: 17)),
          ]))),
        const SizedBox(height: AppSpacing.xs),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          TextButton.icon(onPressed: _pickPhoto, icon: const Icon(LucideIcons.camera, size: 16), label: const Text('Choose photo')),
          if (_imagePath != null) TextButton(onPressed: () => setState(() => _imagePath = null), child: const Text('Remove photo')),
        ]),
        const SizedBox(height: AppSpacing.lg),
        _label('Pet name'),
        TextFormField(controller: _name, textCapitalization: TextCapitalization.words,
          validator: (v) => v == null || v.trim().isEmpty ? 'Please enter your pet name' : null,
          decoration: const InputDecoration(hintText: 'e.g. Bella')),
        const SizedBox(height: AppSpacing.md),
        _label('Species'),
        AppSelectField<String>(label: 'Species', value: _speciesName, items: _options(PetAttributeKind.species, _speciesName), itemLabel: (v) => v, onChanged: (v) => setState(() { _speciesName = v; _species = petSpeciesFromLabel(v); })),
        const SizedBox(height: AppSpacing.md),
        _label('Breed'),
        AppSelectField<String>(label: 'Breed', value: _breed.text.isEmpty ? 'Select breed' : _breed.text, items: ['Select breed', ..._options(PetAttributeKind.breed, _breed.text)], itemLabel: (v) => v, onChanged: (v) => setState(() => _breed.text = v == 'Select breed' ? '' : v)),
        const SizedBox(height: AppSpacing.md),
        _label('Gender'),
        AppSelectField<String>(label: 'Sex', value: _gender, items: _options(PetAttributeKind.sex, _gender), itemLabel: (v) => v, onChanged: (v) => setState(() => _gender = v)),
        const SizedBox(height: AppSpacing.md),
        _label('Date of birth'),
        AppDateField(label: 'Date of birth', value: _dob, firstDate: DateTime(DateTime.now().year - 35), lastDate: DateTime.now(), onChanged: (v) => setState(() => _dob = v)),
        const SizedBox(height: AppSpacing.md),
        _label('Weight (kg)'),
        TextFormField(controller: _weight, keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (v) { if (v == null || v.trim().isEmpty) return null; final value = double.tryParse(v); return value == null || !value.isFinite || value <= 0 ? 'Enter a weight greater than zero' : null; },
          decoration: const InputDecoration(hintText: 'e.g. 8.5')),
        const SizedBox(height: AppSpacing.md),
        _label('Color'),
        AppSelectField<String>(label: 'Color', value: _color.text.isEmpty ? 'Select color' : _color.text, items: ['Select color', ..._options(PetAttributeKind.color, _color.text)], itemLabel: (v) => v, onChanged: (v) => setState(() => _color.text = v == 'Select color' ? '' : v)),
        const SizedBox(height: AppSpacing.md),
        _label('Microchip number'),
        TextFormField(controller: _microchip, decoration: const InputDecoration(hintText: 'Optional')),
        const SizedBox(height: AppSpacing.md),
        _label('Additional notes'),
        TextFormField(controller: _notes, minLines: 3, maxLines: 5,
          decoration: const InputDecoration(hintText: 'Allergies, special needs or anything to remember')),
        const SizedBox(height: AppSpacing.xl),
        PrimaryButton(label: widget.pet == null ? 'Save pet profile' : 'Save changes',
          onPressed: _save, leading: const Icon(LucideIcons.check, size: 18, color: Colors.white)),
      ],
    )),
  );

  Widget _label(String value) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
    child: Text(value, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
  );
}
