// ============================================================================
// BabyCare EPI — 4-Layer Architecture Overview
// Layer         | Responsibility                | Project Files
// ----------------------------------------------------------------------------
// models/       | Immutable domain models       | ChildProfile, VaccineDose, GrowthRecord, MilestoneItem, CaregiverMember
// repositories/ | Firebase Auth, Firestore, CDN | AuthRepository, BabyRepository, PhotoRepository
// state/        | Reactive Provider Brain       | BabyState (ChangeNotifier)
// screens/      | Material 3 Mobile UI          | AuthGate, LoginScreen, HomeShell, DashboardScreen, VaccineScheduleScreen, GrowthTrackerScreen, MilestonesScreen, FamilySharingScreen
// ============================================================================

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'repositories/auth_repository.dart';
import 'screens/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool firebaseReady = false;
  try {
    await Firebase.initializeApp();
    firebaseReady = true;
  } catch (_) {
    firebaseReady = false;
  }

  await AuthRepository.instance.initialize(firebaseAvailable: firebaseReady);
  runApp(const BabyGrowthVaccinesApp());
}

class BabyGrowthVaccinesApp extends StatelessWidget {
  const BabyGrowthVaccinesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BabyCare EPI',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const AuthGate(),
    );
  }
}
