import 'package:flutter/material.dart';
import '../core/services/role_manager.dart';
import '../core/theme/app_theme.dart';
import '../features/role_selection/presentation/role_selection_screen.dart';
import '../features/splash/presentation/splash_screen.dart';
import '../features/owner/dashboard/presentation/owner_dashboard_screen.dart';
import '../features/doctor/dashboard/presentation/doctor_dashboard_screen.dart';

class PaworaApp extends StatelessWidget {
  const PaworaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Pawora',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    builder: (context, child) => GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: child ?? const SizedBox.shrink(),
    ),
    home: const SplashScreen(),
    onGenerateRoute: (settings) {
      switch (settings.name) {
        case '/role-selection':
          return MaterialPageRoute(builder: (_) => const RoleSelectionScreen());
        case '/owner':
          return MaterialPageRoute(builder: (_) => const OwnerDashboardScreen());
        case '/doctor':
          return MaterialPageRoute(builder: (_) => const DoctorDashboardScreen());
        default:
          return MaterialPageRoute(builder: (_) => const SplashScreen());
      }
    },
  );
}

Future<void> openSavedRole(BuildContext context) async {
  final role = await RoleManager.readRole();
  if (!context.mounted) return;
  Navigator.of(context).pushReplacementNamed(
    role == AppRole.owner ? '/owner' :
    role == AppRole.doctor ? '/doctor' : '/role-selection',
  );
}
