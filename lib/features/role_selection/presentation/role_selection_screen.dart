import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/role_manager.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/primary_button.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});
  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  AppRole? _selectedRole;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _redirectIfRoleAlreadySelected();
  }

  Future<void> _redirectIfRoleAlreadySelected() async {
    final role = await RoleManager.readRole();
    if (!mounted || role == null) return;
    Navigator.of(context).pushReplacementNamed(role == AppRole.owner ? '/owner' : '/doctor');
  }

  Future<void> _continue() async {
    final role = _selectedRole;
    if (role == null || _saving) return;
    setState(() => _saving = true);
    await RoleManager.saveRole(role);
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(role == AppRole.owner ? '/owner' : '/doctor');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xxl, AppSpacing.xl, AppSpacing.xl),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(
          width: 62, height: 62,
          decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
          child: const Icon(LucideIcons.pawPrint, color: AppColors.primary, size: 30),
        )),
        const SizedBox(height: AppSpacing.xl),
        Center(child: Text('Welcome to Pawora',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900))),
        const SizedBox(height: AppSpacing.xs),
        Center(child: Text('Choose how you want to use Pawora',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted))),
        const SizedBox(height: AppSpacing.xxl),
        _RoleCard(
          title: 'Pet Owner',
          description: 'Care for your pets, track their health and manage everyday needs.',
          asset: 'assets/images/illustrations/pet-owner-role.svg',
          icon: LucideIcons.heart,
          selected: _selectedRole == AppRole.owner,
          onTap: () => setState(() => _selectedRole = AppRole.owner),
        ),
        const SizedBox(height: AppSpacing.md),
        _RoleCard(
          title: 'Veterinarian',
          description: 'Manage patients, appointments, treatments and your practice.',
          asset: 'assets/images/illustrations/veterinarian-role.svg',
          icon: LucideIcons.stethoscope,
          selected: _selectedRole == AppRole.doctor,
          onTap: () => setState(() => _selectedRole = AppRole.doctor),
        ),
        const SizedBox(height: AppSpacing.xxl),
        PrimaryButton(
          label: _saving ? 'Please wait...' : 'Continue',
          onPressed: _selectedRole == null || _saving ? null : _continue,
          leading: const Icon(LucideIcons.arrowRight, size: 18, color: Colors.white),
        ),
        const SizedBox(height: AppSpacing.md),
        Center(child: Text('Your selected role is saved on this device.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted))),
      ]),
    )),
  );
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.title, required this.description, required this.asset,
    required this.icon, required this.selected, required this.onTap,
  });
  final String title, description, asset;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: selected ? AppColors.surfaceSoft : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: selected ? 1.6 : 1),
        ),
        child: Row(children: [
          SizedBox(width: 92, height: 92, child: SvgPicture.asset(asset, fit: BoxFit.contain)),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900))),
              Icon(icon, size: 19, color: AppColors.primary),
            ]),
            const SizedBox(height: AppSpacing.xs),
            Text(description, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted, height: 1.4)),
          ])),
          const SizedBox(width: AppSpacing.xs),
          Icon(selected ? LucideIcons.circleCheck : LucideIcons.circle,
            color: selected ? AppColors.primary : AppColors.textMuted, size: 21),
        ]),
      ),
    ),
  );
}
