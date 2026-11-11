import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/child_provider.dart';
import 'providers/vaccine_provider.dart';
import 'providers/growth_provider.dart';
import 'providers/milestone_provider.dart';
import 'providers/caregiver_provider.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/dashboard/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BabyGrowthVaccinesApp());
}

class BabyGrowthVaccinesApp extends StatelessWidget {
  const BabyGrowthVaccinesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ChildProvider()),
        ChangeNotifierProvider(create: (_) => VaccineProvider()),
        ChangeNotifierProvider(create: (_) => GrowthProvider()),
        ChangeNotifierProvider(create: (_) => MilestoneProvider()),
        ChangeNotifierProvider(create: (_) => CaregiverProvider()),
      ],
      child: const _AppRoot(),
    );
  }
}

class _AppRoot extends StatefulWidget {
  const _AppRoot();

  @override
  State<_AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<_AppRoot> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  void _loadInitialData() async {
    final auth = context.read<AuthProvider>();
    await auth.init();

    if (!mounted) return;
    final childProvider = context.read<ChildProvider>();
    await childProvider.init();

    if (!mounted) return;
    final activeChild = childProvider.activeChild;
    if (activeChild != null) {
      context.read<VaccineProvider>().loadVaccines(activeChild.id);
      context.read<GrowthProvider>().loadMeasurements(activeChild.id);
      context.read<MilestoneProvider>().loadMilestones(activeChild.id);
      context.read<CaregiverProvider>().loadCaregivers(activeChild.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return MaterialApp(
      title: 'BabyCare - Growth & Vaccines',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: auth.isAuthenticated
          ? const MainNavigationScreen()
          : AuthScreen(
              onAuthenticated: () {
                _loadInitialData();
              },
            ),
    );
  }
}
