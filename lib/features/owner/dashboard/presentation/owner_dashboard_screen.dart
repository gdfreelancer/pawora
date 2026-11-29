import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/services/role_manager.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pawora_card.dart';
import '../../pets/data/pet_store.dart';
import '../../pets/domain/pet.dart';
import '../../pets/presentation/pet_detail_screen.dart';
import '../../pets/presentation/pet_form_screen.dart';
import '../../pets/presentation/pet_list_screen.dart';
import '../../health/presentation/health_tracking_screen.dart';
import '../../health/presentation/appointments_screen.dart';
import '../../additional/presentation/owner_additional_screen.dart';

class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});
  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  int _tab = 0;
  String? _selectedPetId;

  Future<void> _changeRole() async {
    await RoleManager.clearRole();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed('/role-selection');
  }

  Future<void> _addPet() async {
    final pet = await Navigator.of(context).push<Pet>(
      MaterialPageRoute(builder: (_) => const PetFormScreen()),
    );
    if (pet != null) {
      PetStore.instance.add(pet);
      setState(() => _selectedPetId = pet.id);
    }
  }

  void _openSelectedPet(Pet pet) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => PetDetailScreen(
      pet: pet,
      onUpdated: PetStore.instance.update,
      onDeleted: () => PetStore.instance.remove(pet.id),
    )));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: _tab == 2 || _tab == 3 || _tab == 5 ? null : AppBar(
      title: Row(children: [
        Container(width: 34, height: 34, decoration: const BoxDecoration(
          color: AppColors.primarySoft, shape: BoxShape.circle),
          child: const Icon(LucideIcons.pawPrint, color: AppColors.primary, size: 19)),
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
      _OwnerHomeTab(onAddPet: _addPet, onOpenPet: _openSelectedPet,
        onViewPets: () => setState(() => _tab = 1),
        onViewHealth: () => setState(() => _tab = 2),
        onViewAppointments: () => setState(() => _tab = 3),
        onViewMore: () => setState(() => _tab = 5),
        selectedPetId: _selectedPetId,
        onSelectPet: (id) => setState(() => _selectedPetId = id)),
      const PetListScreen(),
      const HealthTrackingScreen(),
      const AppointmentsScreen(),
      _ProfileTab(onChangeRole: _changeRole),
      const OwnerAdditionalScreen(),
    ]),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (value) => setState(() => _tab = value),
      destinations: const [
        NavigationDestination(icon: Icon(LucideIcons.house), label: 'Home'),
        NavigationDestination(icon: Icon(LucideIcons.pawPrint), label: 'My Pets'),
        NavigationDestination(icon: Icon(LucideIcons.heartPulse), label: 'Health'),
        NavigationDestination(icon: Icon(LucideIcons.calendarDays), label: 'Visits'),
        NavigationDestination(icon: Icon(LucideIcons.userRound), label: 'Profile'),
        NavigationDestination(icon: Icon(LucideIcons.grid2x2), label: 'More'),
      ],
    ),
    floatingActionButton: _tab == 1 ? FloatingActionButton.extended(
      onPressed: _addPet, backgroundColor: AppColors.primary, foregroundColor: Colors.white,
      icon: const Icon(LucideIcons.plus), label: const Text('Add pet')) : null,
  );
}

class _OwnerHomeTab extends StatelessWidget {
  const _OwnerHomeTab({required this.onAddPet, required this.onOpenPet,
    required this.onViewPets, required this.onViewHealth, required this.onViewAppointments, required this.onViewMore, required this.selectedPetId, required this.onSelectPet});
  final VoidCallback onAddPet, onViewPets, onViewHealth, onViewAppointments, onViewMore;
  final ValueChanged<Pet> onOpenPet;
  final String? selectedPetId;
  final ValueChanged<String?> onSelectPet;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: PetStore.instance,
    builder: (context, _) {
      final pets = PetStore.instance.pets;
      Pet? selected;
      for (final pet in pets) {
        if (pet.id == selectedPetId) { selected = pet; break; }
      }
      selected ??= pets.isEmpty ? null : pets.first;
      final activePet = selected;
      return ListView(padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 100), children: [
        Text('Hello, Pet Parent!', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        const Text('A little care makes every paw happier.', style: TextStyle(color: AppColors.textMuted)),
        const SizedBox(height: AppSpacing.lg),
        if (activePet == null) _WelcomePetCard(onAdd: onAddPet) else _SelectedPetCard(
          pets: pets, selected: activePet, onSelect: onSelectPet, onOpen: () => onOpenPet(activePet)),
        const SizedBox(height: AppSpacing.lg),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Quick actions', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          TextButton(onPressed: onViewPets, child: const Text('All pets')),
        ]),
        Row(children: [
          Expanded(child: _QuickAction(icon: LucideIcons.pawPrint, label: 'Add pet', onTap: onAddPet)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: _QuickAction(icon: LucideIcons.heartPulse, label: 'Health', onTap: onViewHealth)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: _QuickAction(icon: LucideIcons.calendarDays, label: 'Appointments', onTap: onViewAppointments)),
        ]),
        const SizedBox(height: AppSpacing.lg),
        Text('Your pet care', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: AppSpacing.sm),
        InkWell(onTap: onViewMore, borderRadius: BorderRadius.circular(18), child: PaworaCard(child: Row(children: [
          const Icon(LucideIcons.grid2x2, color: AppColors.primary, size: 25),
          const SizedBox(width: AppSpacing.md),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('More care tools', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
            SizedBox(height: 3), Text('Reminders, training guides, pet shop and emergency support.', style: TextStyle(color: AppColors.textMuted, height: 1.4)),
          ])),
          const Icon(LucideIcons.chevronRight, color: AppColors.textMuted),
        ]))),
      ]);
    },
  );
}

class _WelcomePetCard extends StatelessWidget {
  const _WelcomePetCard({required this.onAdd});
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) => PaworaCard(padding: const EdgeInsets.all(AppSpacing.lg),
    child: Column(children: [
      SizedBox(height: 128, child: SvgPicture.asset('assets/images/pets/dog.svg')),
      const SizedBox(height: AppSpacing.sm),
      Text('Your pet journey starts here', textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
      const SizedBox(height: AppSpacing.xs),
      const Text('Create a profile for your dog, cat or horse and keep their important details close.',
        textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, height: 1.45)),
      const SizedBox(height: AppSpacing.md),
      ElevatedButton.icon(onPressed: onAdd, icon: const Icon(LucideIcons.plus, size: 18), label: const Text('Add your first pet')),
    ]));
}

class _SelectedPetCard extends StatelessWidget {
  const _SelectedPetCard({required this.pets, required this.selected, required this.onSelect, required this.onOpen});
  final List<Pet> pets;
  final Pet selected;
  final ValueChanged<String?> onSelect;
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context) => PaworaCard(padding: const EdgeInsets.all(AppSpacing.md),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('Your pet', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
        if (pets.length > 1) DropdownButton<String>(
          value: selected.id, icon: const Icon(LucideIcons.chevronDown, color: AppColors.primary), underline: const SizedBox.shrink(),
          items: pets.map((pet) => DropdownMenuItem(value: pet.id, child: Text(pet.name))).toList(),
          onChanged: onSelect,
        ),
      ]),
      const SizedBox(height: AppSpacing.sm),
      InkWell(onTap: onOpen, borderRadius: BorderRadius.circular(18),
        child: Row(children: [
          Container(width: 88, height: 88, padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(color: AppColors.surfaceSoft, shape: BoxShape.circle),
            child: selected.imagePath == null ? SvgPicture.asset(selected.species.asset) : ClipOval(child: Image.file(File(selected.imagePath!), fit: BoxFit.cover))),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(selected.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.text)),
            const SizedBox(height: 3),
            Text('${selected.breed.isEmpty ? selected.species.label : selected.breed} • ${selected.ageLabel}',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            const SizedBox(height: 8),
            const Text('View pet profile', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 12)),
          ])),
          const Icon(LucideIcons.chevronRight, color: AppColors.textMuted),
        ])),
    ]));
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(18),
    child: PaworaCard(padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 7),
      child: Column(children: [
        Icon(icon, color: AppColors.primary, size: 23),
        const SizedBox(height: 7),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: AppColors.text, fontWeight: FontWeight.w800)),
      ])));
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({required this.onChangeRole});
  final VoidCallback onChangeRole;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
    Text('Your profile', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
    const SizedBox(height: AppSpacing.lg),
    const PaworaCard(child: Row(children: [
      CircleAvatar(radius: 27, backgroundColor: AppColors.primarySoft,
        child: Icon(LucideIcons.userRound, color: AppColors.primary)),
      SizedBox(width: AppSpacing.md),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Pet Parent', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
        Text('Owner profile setup will be available soon.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
      ]),
    ])),
    const SizedBox(height: AppSpacing.md),
    ListTile(leading: const Icon(LucideIcons.repeat2, color: AppColors.primary),
      title: const Text('Change role'), trailing: const Icon(LucideIcons.chevronRight),
      onTap: onChangeRole),
  ]);
}
