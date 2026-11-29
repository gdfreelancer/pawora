import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';
import '../../../app/app.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _continue();
  }

  Future<void> _continue() async {
    await Future<void>.delayed(const Duration(milliseconds: 2200));
    if (mounted) await openSavedRole(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [AppColors.background, AppColors.surfaceSoft],
      )),
      child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(width: 164, height: 164, child: Lottie.asset(
          'assets/animations/pawora_splash.json',
          repeat: true,
          errorBuilder: (_, __, ___) => SvgPicture.asset('assets/images/pets/dog.svg'),
        )),
        const SizedBox(height: AppSpacing.sm),
        Text('Pawora', style: Theme.of(context).textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w900, color: AppColors.primary, letterSpacing: .3,
        )),
        const SizedBox(height: AppSpacing.xs),
        Text('Every Paw Matters', style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.textMuted, fontWeight: FontWeight.w600,
        )),
      ])),
    ),
  );
}
