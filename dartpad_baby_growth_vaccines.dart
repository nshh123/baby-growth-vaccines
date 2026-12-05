import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BabyCareApp());
}

// ============================================================================
// 0. BUILT-IN ZERO-DEPENDENCY PROVIDER (Works in DartPad Beta without pubspec)
// ============================================================================

class _InheritedChangeNotifier<T extends ChangeNotifier>
    extends InheritedNotifier<T> {
  const _InheritedChangeNotifier({
    required T super.notifier,
    required super.child,
  });
}

class ChangeNotifierProvider<T extends ChangeNotifier> extends StatefulWidget {
  const ChangeNotifierProvider({
    super.key,
    required T Function(BuildContext context) this.create,
    required this.child,
  })  : value = null,
        _disposeOnUnmount = true;

  const ChangeNotifierProvider.value({
    super.key,
    required T this.value,
    required this.child,
  })  : create = null,
        _disposeOnUnmount = false;

  final T Function(BuildContext context)? create;
  final T? value;
  final Widget child;
  final bool _disposeOnUnmount;

  @override
  State<ChangeNotifierProvider<T>> createState() =>
      _ChangeNotifierProviderState<T>();
}

class _ChangeNotifierProviderState<T extends ChangeNotifier>
    extends State<ChangeNotifierProvider<T>> {
  late T _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = widget.value ?? widget.create!(context);
  }

  @override
  void didUpdateWidget(covariant ChangeNotifierProvider<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget._disposeOnUnmount &&
        widget.value != null &&
        widget.value != _notifier) {
      _notifier = widget.value!;
    }
  }

  @override
  void dispose() {
    if (widget._disposeOnUnmount) {
      _notifier.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _InheritedChangeNotifier<T>(
      notifier: _notifier,
      child: widget.child,
    );
  }
}

extension ProviderContextExtension on BuildContext {
  T watch<T extends ChangeNotifier>() {
    final inherited =
        dependOnInheritedWidgetOfExactType<_InheritedChangeNotifier<T>>();
    assert(inherited != null, 'No ChangeNotifierProvider<$T> found in context');
    return inherited!.notifier!;
  }

  T read<T extends ChangeNotifier>() {
    final element =
        getElementForInheritedWidgetOfExactType<_InheritedChangeNotifier<T>>();
    assert(element != null, 'No ChangeNotifierProvider<$T> found in context');
    return (element!.widget as _InheritedChangeNotifier<T>).notifier!;
  }
}

// ============================================================================
// 1. THEME & RWANDA EPI / WHO CONSTANTS
// ============================================================================

class AppColors {
  static const Color primary = Color(0xFF0D9488); // Teal 600
  static const Color primaryDark = Color(0xFF0F766E); // Teal 700
  static const Color primarySoft = Color(0xFFCCFBF1); // Teal 100

  static const Color secondary = Color(0xFF3B82F6); // Blue 500
  static const Color secondarySoft = Color(0xFFDBEAFE);

  static const Color doneGreen = Color(0xFF10B981);
  static const Color doneSoft = Color(0xFFD1FAE5);

  static const Color dueSoonAmber = Color(0xFFF59E0B);
  static const Color dueSoonSoft = Color(0xFFFEF3C7);

  static const Color lateRed = Color(0xFFEF4444);
  static const Color lateSoft = Color(0xFFFEE2E2);

  static const Color pendingGray = Color(0xFF6B7280);
  static const Color pendingSoft = Color(0xFFF3F4F6);

  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Colors.white;
  static const Color cardBorder = Color(0xFFE2E8F0);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);

  static const Color actualMeasurement = Color(0xFFE11D48); // Rose 600
}

String formatDate(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  final day = d.day.toString().padLeft(2, '0');
  return '$day ${months[d.month - 1]} ${d.year}';
}

class WhoPoint {
  const WhoPoint(this.month, this.p3, this.p50, this.p97);
  final double month;
  final double p3;
  final double p50;
  final double p97;
}

class WhoStandards {
  static const List<WhoPoint> boysWeight = [
    WhoPoint(0, 2.5, 3.3, 4.4),
    WhoPoint(1, 3.4, 4.5, 5.8),
    WhoPoint(2, 4.3, 5.6, 7.1),
    WhoPoint(3, 5.0, 6.4, 8.0),
    WhoPoint(4, 5.6, 7.0, 8.7),
    WhoPoint(6, 6.4, 7.9, 9.8),
    WhoPoint(9, 7.1, 8.9, 11.0),
    WhoPoint(12, 7.7, 9.6, 12.0),
  ];

  static const List<WhoPoint> girlsWeight = [
    WhoPoint(0, 2.4, 3.2, 4.2),
    WhoPoint(1, 3.2, 4.2, 5.5),
    WhoPoint(2, 3.9, 5.1, 6.6),
    WhoPoint(3, 4.5, 5.8, 7.5),
    WhoPoint(4, 5.0, 6.4, 8.2),
    WhoPoint(6, 5.7, 7.3, 9.3),
    WhoPoint(9, 6.5, 8.2, 10.5),
    WhoPoint(12, 7.0, 8.9, 11.5),
  ];

  static const List<WhoPoint> boysHeight = [
    WhoPoint(0, 46.3, 49.9, 53.4),
    WhoPoint(1, 50.8, 54.7, 58.6),
    WhoPoint(2, 54.4, 58.4, 62.4),
    WhoPoint(3, 57.3, 61.4, 65.5),
    WhoPoint(4, 59.7, 63.9, 68.0),
    WhoPoint(6, 63.3, 67.6, 71.9),
    WhoPoint(9, 67.7, 72.0, 76.5),
    WhoPoint(12, 71.0, 75.7, 80.5),
  ];

  static const List<WhoPoint> girlsHeight = [
    WhoPoint(0, 45.6, 49.1, 52.7),
    WhoPoint(1, 49.8, 53.7, 57.6),
    WhoPoint(2, 53.0, 57.1, 61.1),
    WhoPoint(3, 55.6, 59.8, 64.0),
    WhoPoint(4, 57.8, 62.1, 66.4),
    WhoPoint(6, 61.2, 65.7, 70.3),
    WhoPoint(9, 65.3, 70.1, 75.0),
    WhoPoint(12, 68.9, 74.0, 79.2),
  ];

  static List<WhoPoint> weightFor(String gender) =>
      gender.toLowerCase() == 'female' ? girlsWeight : boysWeight;

  static List<WhoPoint> heightFor(String gender) =>
      gender.toLowerCase() == 'female' ? girlsHeight : boysHeight;
}

class EpiTemplate {
  const EpiTemplate({
    required this.code,
    required this.name,
    required this.target,
    required this.dueDays,
    required this.ageLabel,
    required this.route,
  });
  final String code;
  final String name;
  final String target;
  final int dueDays;
  final String ageLabel;
  final String route;
}

const List<EpiTemplate> kRwandaEpiTemplates = [
  EpiTemplate(code: 'bcg', name: 'BCG', target: 'Tuberculosis (TB)', dueDays: 0, ageLabel: 'At Birth', route: 'Right Upper Arm (ID)'),
  EpiTemplate(code: 'opv0', name: 'OPV 0 (Oral Polio)', target: 'Poliomyelitis', dueDays: 0, ageLabel: 'At Birth', route: 'Oral (2 drops)'),
  EpiTemplate(code: 'penta1', name: 'Pentavalent 1', target: 'DTP - HepB - Hib', dueDays: 42, ageLabel: '6 Weeks', route: 'Left Thigh (IM)'),
  EpiTemplate(code: 'rota1', name: 'Rotavirus 1', target: 'Rotaviral Diarrhea', dueDays: 42, ageLabel: '6 Weeks', route: 'Oral'),
  EpiTemplate(code: 'pcv1', name: 'PCV 1 (Pneumococcal)', target: 'Pneumonia & Meningitis', dueDays: 42, ageLabel: '6 Weeks', route: 'Right Thigh (IM)'),
  EpiTemplate(code: 'opv1', name: 'OPV 1 (Oral Polio)', target: 'Poliomyelitis', dueDays: 42, ageLabel: '6 Weeks', route: 'Oral (2 drops)'),
  EpiTemplate(code: 'penta2', name: 'Pentavalent 2', target: 'DTP - HepB - Hib', dueDays: 70, ageLabel: '10 Weeks', route: 'Left Thigh (IM)'),
  EpiTemplate(code: 'rota2', name: 'Rotavirus 2', target: 'Rotaviral Diarrhea', dueDays: 70, ageLabel: '10 Weeks', route: 'Oral'),
  EpiTemplate(code: 'pcv2', name: 'PCV 2 (Pneumococcal)', target: 'Pneumonia & Meningitis', dueDays: 70, ageLabel: '10 Weeks', route: 'Right Thigh (IM)'),
  EpiTemplate(code: 'penta3', name: 'Pentavalent 3', target: 'DTP - HepB - Hib', dueDays: 98, ageLabel: '14 Weeks', route: 'Left Thigh (IM)'),
  EpiTemplate(code: 'pcv3', name: 'PCV 3 (Pneumococcal)', target: 'Pneumonia & Meningitis', dueDays: 98, ageLabel: '14 Weeks', route: 'Right Thigh (IM)'),
  EpiTemplate(code: 'ipv1', name: 'IPV (Inactivated Polio)', target: 'Poliomyelitis', dueDays: 98, ageLabel: '14 Weeks', route: 'Right Thigh (IM)'),
  EpiTemplate(code: 'mr1', name: 'Measles-Rubella 1', target: 'Measles & Rubella', dueDays: 270, ageLabel: '9 Months', route: 'Right Upper Arm (SC)'),
  EpiTemplate(code: 'yf1', name: 'Yellow Fever', target: 'Yellow Fever Virus', dueDays: 270, ageLabel: '9 Months', route: 'Left Upper Arm (SC)'),
  EpiTemplate(code: 'mr2', name: 'Measles-Rubella 2', target: 'Measles & Rubella Booster', dueDays: 450, ageLabel: '15 Months', route: 'Right Upper Arm (SC)'),
];

// ============================================================================
// 2. DOMAIN MODELS (Layer 1: models/)
// ============================================================================

enum VaccineStatus { done, dueSoon, late, pending }

class MockUser {
  const MockUser({
    required this.uid,
    required this.email,
    required this.displayName,
  });
  final String uid;
  final String email;
  final String displayName;
}

class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.name,
    required this.gender,
    required this.dateOfBirth,
    required this.birthWeight,
    required this.birthHeight,
    required this.bloodGroup,
    required this.allergies,
    required this.shareCode,
    required this.clinicCardNumber,
    required this.caregiverUids,
    this.photoUrl,
  });

  final String id;
  final String name;
  final String gender;
  final DateTime dateOfBirth;
  final double birthWeight;
  final double birthHeight;
  final String bloodGroup;
  final String allergies;
  final String shareCode;
  final String clinicCardNumber;
  final List<String> caregiverUids;
  final String? photoUrl;

  int get ageInDays => DateTime.now().difference(dateOfBirth).inDays;
  int get ageInWeeks => (ageInDays / 7).floor();

  String get formattedAge {
    final days = ageInDays;
    if (days < 0) return 'Newborn';
    if (days < 14) return '$days Days Old';
    if (days < 90) return '$ageInWeeks Weeks Old';
    final months = (days / 30.4375).floor();
    return '$months Months Old';
  }

  ChildProfile copyWith({
    String? name,
    String? gender,
    DateTime? dateOfBirth,
    double? birthWeight,
    double? birthHeight,
    String? bloodGroup,
    String? allergies,
    List<String>? caregiverUids,
    String? photoUrl,
  }) {
    return ChildProfile(
      id: id,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      birthWeight: birthWeight ?? this.birthWeight,
      birthHeight: birthHeight ?? this.birthHeight,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      allergies: allergies ?? this.allergies,
      shareCode: shareCode,
      clinicCardNumber: clinicCardNumber,
      caregiverUids: caregiverUids ?? this.caregiverUids,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}

class VaccineDose {
  const VaccineDose({
    required this.id,
    required this.name,
    required this.diseaseTarget,
    required this.dueAgeDays,
    required this.ageLabel,
    required this.route,
    this.isGiven = false,
    this.dateAdministered,
    this.clinicName,
    this.batchNumber,
    this.notes,
    this.isCustom = false,
  });

  final String id;
  final String name;
  final String diseaseTarget;
  final int dueAgeDays;
  final String ageLabel;
  final String route;
  final bool isGiven;
  final DateTime? dateAdministered;
  final String? clinicName;
  final String? batchNumber;
  final String? notes;
  final bool isCustom;

  DateTime targetDate(DateTime dob) => dob.add(Duration(days: dueAgeDays));

  VaccineStatus statusFor(DateTime dob) {
    if (isGiven) return VaccineStatus.done;
    final diffDays = targetDate(dob).difference(DateTime.now()).inDays;
    if (diffDays < -7) return VaccineStatus.late;
    if (diffDays <= 14) return VaccineStatus.dueSoon;
    return VaccineStatus.pending;
  }

  VaccineDose copyWith({
    bool? isGiven,
    DateTime? dateAdministered,
    String? clinicName,
    String? batchNumber,
    String? notes,
  }) {
    return VaccineDose(
      id: id,
      name: name,
      diseaseTarget: diseaseTarget,
      dueAgeDays: dueAgeDays,
      ageLabel: ageLabel,
      route: route,
      isGiven: isGiven ?? this.isGiven,
      dateAdministered: dateAdministered ?? this.dateAdministered,
      clinicName: clinicName ?? this.clinicName,
      batchNumber: batchNumber ?? this.batchNumber,
      notes: notes ?? this.notes,
      isCustom: isCustom,
    );
  }
}

class GrowthRecord {
  const GrowthRecord({
    required this.id,
    required this.date,
    required this.weight,
    required this.height,
    this.headCircumference,
    this.notes,
    this.loggedBy,
  });

  final String id;
  final DateTime date;
  final double weight;
  final double height;
  final double? headCircumference;
  final String? notes;
  final String? loggedBy;
}

class MilestoneItem {
  const MilestoneItem({
    required this.id,
    required this.title,
    required this.category,
    required this.expectedAgeMonths,
    this.isCompleted = false,
    this.completedDate,
  });

  final String id;
  final String title;
  final String category;
  final int expectedAgeMonths;
  final bool isCompleted;
  final DateTime? completedDate;

  MilestoneItem copyWith({bool? isCompleted, DateTime? completedDate}) {
    return MilestoneItem(
      id: id,
      title: title,
      category: category,
      expectedAgeMonths: expectedAgeMonths,
      isCompleted: isCompleted ?? this.isCompleted,
      completedDate: completedDate,
    );
  }
}

class CaregiverMember {
  const CaregiverMember({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.permission,
    required this.joinedAt,
  });

  final String uid;
  final String name;
  final String email;
  final String role;
  final String permission;
  final DateTime joinedAt;
}

// ============================================================================
// 3. REACTIVE FIREBASE SIMULATION ENGINE (DartPad Web-Safe)
//    Includes 2 Inbuilt Co-Parent Demo Accounts:
//      1) sam@gmail.com  / password123 (Sam Nshuti — Mother · Owner)
//      2) keza@gmail.com / password123 (Keza Diane — Father · Co-Parent)
// ============================================================================

class MockFirebaseAuthException implements Exception {
  MockFirebaseAuthException(this.code);
  final String code;
  @override
  String toString() => 'FirebaseAuthException: $code';
}

class MockFirestoreException implements Exception {
  MockFirestoreException(this.message);
  final String message;
  @override
  String toString() => message;
}

class ChildBundleSnapshot {
  const ChildBundleSnapshot({
    required this.children,
    required this.vaccinesByChild,
    required this.growthByChild,
    required this.milestonesByChild,
    required this.caregiversByChild,
  });

  final List<ChildProfile> children;
  final Map<String, List<VaccineDose>> vaccinesByChild;
  final Map<String, List<GrowthRecord>> growthByChild;
  final Map<String, List<MilestoneItem>> milestonesByChild;
  final Map<String, List<CaregiverMember>> caregiversByChild;
}

class FirebaseBackend {
  FirebaseBackend._() {
    _seedInitialDemoFamily();
  }

  static final FirebaseBackend instance = FirebaseBackend._();

  // Two inbuilt demo accounts for presentation + any newly registered accounts
  final Map<String, String> _passwords = {
    'sam@gmail.com': 'password123',
    'keza@gmail.com': 'password123',
  };

  final Map<String, MockUser> _usersByEmail = {
    'sam@gmail.com': const MockUser(
      uid: 'uid_sam_01',
      email: 'sam@gmail.com',
      displayName: 'Sam Nshuti',
    ),
    'keza@gmail.com': const MockUser(
      uid: 'uid_keza_02',
      email: 'keza@gmail.com',
      displayName: 'Keza Diane',
    ),
  };

  MockUser? _currentUser;
  final StreamController<MockUser?> _authController =
      StreamController<MockUser?>.broadcast();

  final Map<String, ChildProfile> _children = {};
  final Map<String, List<VaccineDose>> _vaccines = {};
  final Map<String, List<GrowthRecord>> _growth = {};
  final Map<String, List<MilestoneItem>> _milestones = {};
  final Map<String, List<CaregiverMember>> _caregivers = {};

  final Map<String, StreamController<ChildBundleSnapshot>> _userStreams = {};
  bool rulesViolated = false;

  MockUser? get currentUser => _currentUser;

  Stream<MockUser?> get authStateChanges async* {
    yield _currentUser;
    yield* _authController.stream;
  }

  void _seedInitialDemoFamily() {
    final dob = DateTime.now().subtract(const Duration(days: 70)); // 10 weeks old
    const childId = 'child_liam_001';

    _children[childId] = ChildProfile(
      id: childId,
      name: 'Liam Mugisha',
      gender: 'Male',
      dateOfBirth: dob,
      birthWeight: 3.4,
      birthHeight: 50.0,
      bloodGroup: 'O+',
      allergies: 'None known',
      shareCode: 'BABY-9824',
      clinicCardNumber: 'RW-EPI-2026-0812',
      caregiverUids: const ['uid_sam_01', 'uid_keza_02'],
    );

    _vaccines[childId] = kRwandaEpiTemplates.map((t) {
      final given = t.dueDays <= 42; // Birth & 6-Week vaccines already given
      return VaccineDose(
        id: '${t.code}_$childId',
        name: t.name,
        diseaseTarget: t.target,
        dueAgeDays: t.dueDays,
        ageLabel: t.ageLabel,
        route: t.route,
        isGiven: given,
        dateAdministered: given ? dob.add(Duration(days: t.dueDays + 1)) : null,
        clinicName: given
            ? (t.dueDays == 0 ? 'CHUK Maternity Clinic' : 'Kibagabaga Hospital')
            : null,
        batchNumber: given ? 'LOT-RW-${204 + t.dueDays}' : null,
      );
    }).toList();

    _growth[childId] = [
      GrowthRecord(
        id: 'gr_1',
        date: dob,
        weight: 3.4,
        height: 50.0,
        headCircumference: 35.0,
        notes: 'Birth record at CHUK Maternity',
        loggedBy: 'Sam Nshuti',
      ),
      GrowthRecord(
        id: 'gr_2',
        date: dob.add(const Duration(days: 14)),
        weight: 3.9,
        height: 52.2,
        headCircumference: 36.2,
        notes: '2-week neonatal checkup',
        loggedBy: 'Sam Nshuti',
      ),
      GrowthRecord(
        id: 'gr_3',
        date: dob.add(const Duration(days: 42)),
        weight: 4.9,
        height: 56.5,
        headCircumference: 38.0,
        notes: '6-week EPI immunization visit',
        loggedBy: 'Keza Diane',
      ),
      GrowthRecord(
        id: 'gr_4',
        date: dob.add(const Duration(days: 68)),
        weight: 5.8,
        height: 59.2,
        headCircumference: 39.5,
        notes: '10-week wellness visit · Healthy gain',
        loggedBy: 'Sam Nshuti',
      ),
    ];

    _milestones[childId] = [
      MilestoneItem(
        id: 'ms_1',
        title: 'Calms down when spoken to or picked up',
        category: 'Social & Emotional',
        expectedAgeMonths: 2,
        isCompleted: true,
        completedDate: DateTime.now().subtract(const Duration(days: 18)),
      ),
      MilestoneItem(
        id: 'ms_2',
        title: 'Smiles spontaneously when you talk to him',
        category: 'Social & Emotional',
        expectedAgeMonths: 2,
        isCompleted: true,
        completedDate: DateTime.now().subtract(const Duration(days: 14)),
      ),
      MilestoneItem(
        id: 'ms_3',
        title: 'Holds head steady during tummy time',
        category: 'Motor',
        expectedAgeMonths: 2,
        isCompleted: true,
        completedDate: DateTime.now().subtract(const Duration(days: 9)),
      ),
      MilestoneItem(
        id: 'ms_4',
        title: 'Makes cooing and gurgling vowel sounds',
        category: 'Communication',
        expectedAgeMonths: 2,
        isCompleted: true,
        completedDate: DateTime.now().subtract(const Duration(days: 4)),
      ),
      const MilestoneItem(
        id: 'ms_5',
        title: 'Pushes up onto elbows/forearms on tummy',
        category: 'Motor',
        expectedAgeMonths: 4,
      ),
      const MilestoneItem(
        id: 'ms_6',
        title: 'Reaches out to grasp dangling rattle',
        category: 'Cognitive',
        expectedAgeMonths: 4,
      ),
      const MilestoneItem(
        id: 'ms_7',
        title: 'Chuckles softly and turns toward voices',
        category: 'Communication',
        expectedAgeMonths: 4,
      ),
      const MilestoneItem(
        id: 'ms_8',
        title: 'Rolls over from tummy to back',
        category: 'Motor',
        expectedAgeMonths: 6,
      ),
      const MilestoneItem(
        id: 'ms_9',
        title: 'Sits briefly without support',
        category: 'Motor',
        expectedAgeMonths: 6,
      ),
      const MilestoneItem(
        id: 'ms_10',
        title: 'Babbles consonant strings ("mama", "dada")',
        category: 'Communication',
        expectedAgeMonths: 9,
      ),
    ];

    _caregivers[childId] = [
      CaregiverMember(
        uid: 'uid_sam_01',
        name: 'Sam Nshuti',
        email: 'sam@gmail.com',
        role: 'Mother',
        permission: 'Owner',
        joinedAt: dob,
      ),
      CaregiverMember(
        uid: 'uid_keza_02',
        name: 'Keza Diane',
        email: 'keza@gmail.com',
        role: 'Father',
        permission: 'Editor',
        joinedAt: dob.add(const Duration(days: 3)),
      ),
    ];
  }

  ChildBundleSnapshot _buildBundle(String uid) {
    if (rulesViolated) {
      throw MockFirestoreException(
        '[cloud_firestore/permission-denied] Caller uid is not authorized by firestore.rules (caregiverUids check failed).',
      );
    }

    final userChildren = _children.values
        .where((c) => c.caregiverUids.contains(uid))
        .toList();

    final vacMap = <String, List<VaccineDose>>{};
    final grMap = <String, List<GrowthRecord>>{};
    final msMap = <String, List<MilestoneItem>>{};
    final cgMap = <String, List<CaregiverMember>>{};

    for (final c in userChildren) {
      vacMap[c.id] = List<VaccineDose>.from(_vaccines[c.id] ?? []);
      final sortedGr = List<GrowthRecord>.from(_growth[c.id] ?? [])
        ..sort((a, b) => a.date.compareTo(b.date));
      grMap[c.id] = sortedGr;
      msMap[c.id] = List<MilestoneItem>.from(_milestones[c.id] ?? []);
      cgMap[c.id] = List<CaregiverMember>.from(_caregivers[c.id] ?? []);
    }

    return ChildBundleSnapshot(
      children: userChildren,
      vaccinesByChild: vacMap,
      growthByChild: grMap,
      milestonesByChild: msMap,
      caregiversByChild: cgMap,
    );
  }

  Stream<ChildBundleSnapshot> watchUserFamily(String uid) async* {
    _userStreams.putIfAbsent(
      uid,
      () => StreamController<ChildBundleSnapshot>.broadcast(),
    );
    try {
      yield _buildBundle(uid);
    } catch (e) {
      yield* Stream.error(e);
    }
    yield* _userStreams[uid]!.stream;
  }

  void _broadcastAll() {
    for (final entry in _userStreams.entries) {
      try {
        entry.value.add(_buildBundle(entry.key));
      } catch (e) {
        entry.value.addError(e);
      }
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    await Future.delayed(const Duration(milliseconds: 220));
    final clean = email.trim().toLowerCase();
    if (!_passwords.containsKey(clean)) {
      throw MockFirebaseAuthException('user-not-found');
    }
    if (_passwords[clean] != password) {
      throw MockFirebaseAuthException('wrong-password');
    }
    _currentUser = _usersByEmail[clean];
    _authController.add(_currentUser);
    _broadcastAll();
  }

  Future<void> createUser({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 250));
    final clean = email.trim().toLowerCase();
    if (_passwords.containsKey(clean)) {
      throw MockFirebaseAuthException('email-already-in-use');
    }
    if (password.length < 6) {
      throw MockFirebaseAuthException('weak-password');
    }
    final uid = 'uid_${DateTime.now().millisecondsSinceEpoch}';
    final user = MockUser(
      uid: uid,
      email: clean,
      displayName: name.trim().isEmpty ? 'Caregiver' : name.trim(),
    );
    _passwords[clean] = password;
    _usersByEmail[clean] = user;
    _currentUser = user;
    _authController.add(_currentUser);
    _broadcastAll();
  }

  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 100));
    _currentUser = null;
    _authController.add(null);
  }

  void toggleRuleViolation() {
    rulesViolated = !rulesViolated;
    _broadcastAll();
  }

  void _checkRules() {
    if (rulesViolated) {
      throw MockFirestoreException(
        '[cloud_firestore/permission-denied] Missing or insufficient permissions.',
      );
    }
  }

  Future<String> addChildForUser({
    required MockUser user,
    required String name,
    required String gender,
    required DateTime dob,
    required double birthWeight,
    required double birthHeight,
    required String bloodGroup,
    required String allergies,
    String? photoUrl,
  }) async {
    _checkRules();
    await Future.delayed(const Duration(milliseconds: 150));
    final id = 'child_${DateTime.now().millisecondsSinceEpoch}';
    final code = 'BABY-${1000 + math.Random().nextInt(8999)}';
    final card = 'RW-EPI-${DateTime.now().year}-${1000 + _children.length * 117}';

    _children[id] = ChildProfile(
      id: id,
      name: name,
      gender: gender,
      dateOfBirth: dob,
      birthWeight: birthWeight,
      birthHeight: birthHeight,
      bloodGroup: bloodGroup,
      allergies: allergies,
      shareCode: code,
      clinicCardNumber: card,
      caregiverUids: [user.uid],
      photoUrl: photoUrl,
    );

    _vaccines[id] = kRwandaEpiTemplates
        .map((t) => VaccineDose(
              id: '${t.code}_$id',
              name: t.name,
              diseaseTarget: t.target,
              dueAgeDays: t.dueDays,
              ageLabel: t.ageLabel,
              route: t.route,
            ))
        .toList();

    _growth[id] = [
      GrowthRecord(
        id: 'gr_${DateTime.now().millisecondsSinceEpoch}',
        date: dob,
        weight: birthWeight,
        height: birthHeight,
        notes: 'Birth measurement',
        loggedBy: user.displayName,
      ),
    ];

    _milestones[id] = _milestones['child_liam_001']!
        .map((m) => MilestoneItem(
              id: '${m.id}_$id',
              title: m.title,
              category: m.category,
              expectedAgeMonths: m.expectedAgeMonths,
            ))
        .toList();

    _caregivers[id] = [
      CaregiverMember(
        uid: user.uid,
        name: user.displayName,
        email: user.email,
        role: 'Parent',
        permission: 'Owner',
        joinedAt: DateTime.now(),
      ),
    ];

    _broadcastAll();
    return id;
  }

  Future<void> updateChild(ChildProfile updated) async {
    _checkRules();
    await Future.delayed(const Duration(milliseconds: 120));
    _children[updated.id] = updated;
    _broadcastAll();
  }

  Future<bool> joinChildByShareCode(MockUser user, String shareCode) async {
    _checkRules();
    await Future.delayed(const Duration(milliseconds: 180));
    final normalized = shareCode.trim().toUpperCase();
    final match = _children.values
        .where((c) => c.shareCode.toUpperCase() == normalized)
        .toList();
    if (match.isEmpty) return false;

    final target = match.first;
    if (!target.caregiverUids.contains(user.uid)) {
      _children[target.id] = target.copyWith(
        caregiverUids: [...target.caregiverUids, user.uid],
      );
      _caregivers.putIfAbsent(target.id, () => []).add(
            CaregiverMember(
              uid: user.uid,
              name: user.displayName,
              email: user.email,
              role: 'Co-Parent',
              permission: 'Editor',
              joinedAt: DateTime.now(),
            ),
          );
      _broadcastAll();
    }
    return true;
  }

  Future<void> markVaccineGiven({
    required String childId,
    required String vaccineId,
    required DateTime dateAdministered,
    required String clinicName,
    String? batchNumber,
    String? notes,
  }) async {
    _checkRules();
    await Future.delayed(const Duration(milliseconds: 120));
    final list = _vaccines[childId];
    if (list == null) return;
    final idx = list.indexWhere((v) => v.id == vaccineId);
    if (idx != -1) {
      list[idx] = list[idx].copyWith(
        isGiven: true,
        dateAdministered: dateAdministered,
        clinicName: clinicName,
        batchNumber: batchNumber,
        notes: notes,
      );
      _broadcastAll();
    }
  }

  Future<void> addCustomVaccine({
    required String childId,
    required String name,
    required String target,
    required int dueAgeDays,
    required String ageLabel,
    required String route,
  }) async {
    _checkRules();
    await Future.delayed(const Duration(milliseconds: 120));
    final list = _vaccines.putIfAbsent(childId, () => []);
    list.add(
      VaccineDose(
        id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        diseaseTarget: target,
        dueAgeDays: dueAgeDays,
        ageLabel: ageLabel,
        route: route,
        isCustom: true,
      ),
    );
    list.sort((a, b) => a.dueAgeDays.compareTo(b.dueAgeDays));
    _broadcastAll();
  }

  Future<void> addGrowthRecord(String childId, GrowthRecord record) async {
    _checkRules();
    await Future.delayed(const Duration(milliseconds: 120));
    final list = _growth.putIfAbsent(childId, () => []);
    list.add(record);
    _broadcastAll();
  }

  Future<void> deleteGrowthRecord(String childId, String recordId) async {
    _checkRules();
    await Future.delayed(const Duration(milliseconds: 100));
    _growth[childId]?.removeWhere((r) => r.id == recordId);
    _broadcastAll();
  }

  Future<void> toggleMilestone(String childId, String milestoneId) async {
    _checkRules();
    await Future.delayed(const Duration(milliseconds: 90));
    final list = _milestones[childId];
    if (list == null) return;
    final idx = list.indexWhere((m) => m.id == milestoneId);
    if (idx != -1) {
      final cur = list[idx];
      final next = !cur.isCompleted;
      list[idx] = cur.copyWith(
        isCompleted: next,
        completedDate: next ? DateTime.now() : null,
      );
      _broadcastAll();
    }
  }

  Future<void> inviteCaregiver({
    required String childId,
    required String name,
    required String email,
    required String role,
    required String permission,
  }) async {
    _checkRules();
    await Future.delayed(const Duration(milliseconds: 140));
    final cleanEmail = email.trim().toLowerCase();
    final existingUser = _usersByEmail[cleanEmail];
    final cgUid = existingUser?.uid ?? 'uid_${DateTime.now().millisecondsSinceEpoch}';

    if (existingUser != null) {
      final child = _children[childId];
      if (child != null && !child.caregiverUids.contains(cgUid)) {
        _children[childId] = child.copyWith(
          caregiverUids: [...child.caregiverUids, cgUid],
        );
      }
    }

    _caregivers.putIfAbsent(childId, () => []).add(
          CaregiverMember(
            uid: cgUid,
            name: name.trim(),
            email: cleanEmail,
            role: role,
            permission: permission,
            joinedAt: DateTime.now(),
          ),
        );
    _broadcastAll();
  }

  Future<void> removeCaregiver(String childId, String caregiverUid) async {
    _checkRules();
    await Future.delayed(const Duration(milliseconds: 100));
    _caregivers[childId]?.removeWhere((c) => c.uid == caregiverUid);
    final child = _children[childId];
    if (child != null) {
      _children[childId] = child.copyWith(
        caregiverUids: child.caregiverUids.where((id) => id != caregiverUid).toList(),
      );
    }
    _broadcastAll();
  }
}

// ============================================================================
// 4. REPOSITORY & PROVIDER STATE BRAIN (Layers 2 & 3: repositories/ & state/)
// ============================================================================

class BabyRepository {
  BabyRepository(this.user);
  final MockUser user;

  Stream<ChildBundleSnapshot> watchFamily() =>
      FirebaseBackend.instance.watchUserFamily(user.uid);

  Future<String> addChild({
    required String name,
    required String gender,
    required DateTime dob,
    required double birthWeight,
    required double birthHeight,
    required String bloodGroup,
    required String allergies,
    String? photoUrl,
  }) =>
      FirebaseBackend.instance.addChildForUser(
        user: user,
        name: name,
        gender: gender,
        dob: dob,
        birthWeight: birthWeight,
        birthHeight: birthHeight,
        bloodGroup: bloodGroup,
        allergies: allergies,
        photoUrl: photoUrl,
      );

  Future<void> updateChild(ChildProfile updated) =>
      FirebaseBackend.instance.updateChild(updated);

  Future<bool> joinByShareCode(String code) =>
      FirebaseBackend.instance.joinChildByShareCode(user, code);

  Future<void> markVaccineGiven({
    required String childId,
    required String vaccineId,
    required DateTime date,
    required String clinic,
    String? batch,
    String? notes,
  }) =>
      FirebaseBackend.instance.markVaccineGiven(
        childId: childId,
        vaccineId: vaccineId,
        dateAdministered: date,
        clinicName: clinic,
        batchNumber: batch,
        notes: notes,
      );

  Future<void> addCustomVaccine({
    required String childId,
    required String name,
    required String target,
    required int dueAgeDays,
    required String ageLabel,
    required String route,
  }) =>
      FirebaseBackend.instance.addCustomVaccine(
        childId: childId,
        name: name,
        target: target,
        dueAgeDays: dueAgeDays,
        ageLabel: ageLabel,
        route: route,
      );

  Future<void> addGrowth(String childId, GrowthRecord record) =>
      FirebaseBackend.instance.addGrowthRecord(childId, record);

  Future<void> deleteGrowth(String childId, String recordId) =>
      FirebaseBackend.instance.deleteGrowthRecord(childId, recordId);

  Future<void> toggleMilestone(String childId, String milestoneId) =>
      FirebaseBackend.instance.toggleMilestone(childId, milestoneId);

  Future<void> inviteCaregiver({
    required String childId,
    required String name,
    required String email,
    required String role,
    required String permission,
  }) =>
      FirebaseBackend.instance.inviteCaregiver(
        childId: childId,
        name: name,
        email: email,
        role: role,
        permission: permission,
      );

  Future<void> removeCaregiver(String childId, String uid) =>
      FirebaseBackend.instance.removeCaregiver(childId, uid);
}

class PhotoRepository {
  Future<String> uploadSimulatedBabyPhoto() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return 'https://images.unsplash.com/photo-1519689680058-324335c77eba?w=300&q=80';
  }
}

class BabyState extends ChangeNotifier {
  BabyState(this._repo, this._photos) {
    _sub = _repo.watchFamily().listen(
      (bundle) {
        _children = bundle.children;
        _vaccinesByChild = bundle.vaccinesByChild;
        _growthByChild = bundle.growthByChild;
        _milestonesByChild = bundle.milestonesByChild;
        _caregiversByChild = bundle.caregiversByChild;

        if (_children.isNotEmpty) {
          final stillExists = _children.any((c) => c.id == _activeChildId);
          if (!stillExists) {
            _activeChildId = _children.first.id;
          }
        } else {
          _activeChildId = null;
        }
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _loading = false;
        _error = e.toString();
        notifyListeners();
      },
    );
  }

  final BabyRepository _repo;
  final PhotoRepository _photos;
  StreamSubscription<ChildBundleSnapshot>? _sub;

  List<ChildProfile> _children = [];
  String? _activeChildId;
  Map<String, List<VaccineDose>> _vaccinesByChild = {};
  Map<String, List<GrowthRecord>> _growthByChild = {};
  Map<String, List<MilestoneItem>> _milestonesByChild = {};
  Map<String, List<CaregiverMember>> _caregiversByChild = {};

  bool _loading = true;
  String? _error;
  String _vaccineFilter = 'All'; // 'All', 'Done', 'Due', 'Late'
  String _growthMetric = 'Weight'; // 'Weight', 'Height'

  bool get loading => _loading;
  String? get error => _error;
  List<ChildProfile> get children => _children;
  MockUser get currentUser => _repo.user;

  ChildProfile? get activeChild {
    if (_activeChildId == null || _children.isEmpty) return null;
    return _children.firstWhere(
      (c) => c.id == _activeChildId,
      orElse: () => _children.first,
    );
  }

  List<VaccineDose> get vaccines =>
      activeChild == null ? [] : (_vaccinesByChild[activeChild!.id] ?? []);

  List<GrowthRecord> get measurements =>
      activeChild == null ? [] : (_growthByChild[activeChild!.id] ?? []);

  List<MilestoneItem> get milestones =>
      activeChild == null ? [] : (_milestonesByChild[activeChild!.id] ?? []);

  List<CaregiverMember> get caregivers =>
      activeChild == null ? [] : (_caregiversByChild[activeChild!.id] ?? []);

  String get vaccineFilter => _vaccineFilter;
  String get growthMetric => _growthMetric;

  // Computed getters (Habit 2: never stored, always derived)
  int get doneVaccinesCount {
    final child = activeChild;
    if (child == null) return 0;
    return vaccines
        .where((v) => v.statusFor(child.dateOfBirth) == VaccineStatus.done)
        .length;
  }

  int get dueVaccinesCount {
    final child = activeChild;
    if (child == null) return 0;
    return vaccines
        .where((v) => v.statusFor(child.dateOfBirth) == VaccineStatus.dueSoon)
        .length;
  }

  int get lateVaccinesCount {
    final child = activeChild;
    if (child == null) return 0;
    return vaccines
        .where((v) => v.statusFor(child.dateOfBirth) == VaccineStatus.late)
        .length;
  }

  List<VaccineDose> get filteredVaccines {
    final child = activeChild;
    if (child == null) return [];
    if (_vaccineFilter == 'All') return vaccines;
    return vaccines.where((v) {
      final st = v.statusFor(child.dateOfBirth);
      if (_vaccineFilter == 'Done') return st == VaccineStatus.done;
      if (_vaccineFilter == 'Due') return st == VaccineStatus.dueSoon;
      if (_vaccineFilter == 'Late') return st == VaccineStatus.late;
      return true;
    }).toList();
  }

  VaccineDose? get nextUpcomingVaccine {
    final pending = vaccines.where((v) => !v.isGiven).toList();
    if (pending.isEmpty) return null;
    pending.sort((a, b) => a.dueAgeDays.compareTo(b.dueAgeDays));
    return pending.first;
  }

  GrowthRecord? get latestGrowth =>
      measurements.isNotEmpty ? measurements.last : null;

  double get weightDelta {
    if (measurements.length < 2) return 0.0;
    return measurements.last.weight -
        measurements[measurements.length - 2].weight;
  }

  double get heightDelta {
    if (measurements.length < 2) return 0.0;
    return measurements.last.height -
        measurements[measurements.length - 2].height;
  }

  int get completedMilestonesCount =>
      milestones.where((m) => m.isCompleted).length;

  void selectChild(String id) {
    _activeChildId = id;
    notifyListeners();
  }

  void setVaccineFilter(String f) {
    _vaccineFilter = f;
    notifyListeners();
  }

  void setGrowthMetric(String m) {
    _growthMetric = m;
    notifyListeners();
  }

  Future<String> pickAndUploadPhoto() => _photos.uploadSimulatedBabyPhoto();

  Future<void> addChild({
    required String name,
    required String gender,
    required DateTime dob,
    required double birthWeight,
    required double birthHeight,
    required String bloodGroup,
    required String allergies,
    String? photoUrl,
  }) async {
    final newId = await _repo.addChild(
      name: name,
      gender: gender,
      dob: dob,
      birthWeight: birthWeight,
      birthHeight: birthHeight,
      bloodGroup: bloodGroup,
      allergies: allergies,
      photoUrl: photoUrl,
    );
    _activeChildId = newId;
    notifyListeners();
  }

  Future<void> updateChild(ChildProfile updated) => _repo.updateChild(updated);

  Future<bool> joinByShareCode(String code) => _repo.joinByShareCode(code);

  Future<void> markVaccineGiven({
    required String vaccineId,
    required DateTime date,
    required String clinic,
    String? batch,
    String? notes,
  }) async {
    if (activeChild == null) return;
    await _repo.markVaccineGiven(
      childId: activeChild!.id,
      vaccineId: vaccineId,
      date: date,
      clinic: clinic,
      batch: batch,
      notes: notes,
    );
  }

  Future<void> addCustomVaccine({
    required String name,
    required String target,
    required int dueAgeDays,
    required String ageLabel,
    required String route,
  }) async {
    if (activeChild == null) return;
    await _repo.addCustomVaccine(
      childId: activeChild!.id,
      name: name,
      target: target,
      dueAgeDays: dueAgeDays,
      ageLabel: ageLabel,
      route: route,
    );
  }

  Future<void> addGrowth({
    required DateTime date,
    required double weight,
    required double height,
    double? head,
    String? notes,
  }) async {
    if (activeChild == null) return;
    await _repo.addGrowth(
      activeChild!.id,
      GrowthRecord(
        id: 'gr_${DateTime.now().millisecondsSinceEpoch}',
        date: date,
        weight: weight,
        height: height,
        headCircumference: head,
        notes: notes,
        loggedBy: currentUser.displayName,
      ),
    );
  }

  Future<void> deleteGrowth(GrowthRecord r) async {
    if (activeChild == null) return;
    await _repo.deleteGrowth(activeChild!.id, r.id);
  }

  Future<void> restoreGrowth(GrowthRecord r) async {
    if (activeChild == null) return;
    await _repo.addGrowth(activeChild!.id, r);
  }

  Future<void> toggleMilestone(String milestoneId) async {
    if (activeChild == null) return;
    await _repo.toggleMilestone(activeChild!.id, milestoneId);
  }

  Future<void> inviteCaregiver({
    required String name,
    required String email,
    required String role,
    required String permission,
  }) async {
    if (activeChild == null) return;
    await _repo.inviteCaregiver(
      childId: activeChild!.id,
      name: name,
      email: email,
      role: role,
      permission: permission,
    );
  }

  Future<void> removeCaregiver(String uid) async {
    if (activeChild == null) return;
    await _repo.removeCaregiver(activeChild!.id, uid);
  }

  Future<void> simulateCoParentCloudUpdate() async {
    final child = activeChild;
    if (child == null) return;
    final latest = latestGrowth;
    final nextW = double.parse(((latest?.weight ?? 5.8) + 0.3).toStringAsFixed(1));
    final nextH = double.parse(((latest?.height ?? 59.2) + 0.8).toStringAsFixed(1));
    await _repo.addGrowth(
      child.id,
      GrowthRecord(
        id: 'gr_sync_${DateTime.now().millisecondsSinceEpoch}',
        date: DateTime.now(),
        weight: nextW,
        height: nextH,
        headCircumference: 40.1,
        notes: 'Synced live from Co-Parent device',
        loggedBy: currentUser.email == 'sam@gmail.com' ? 'Keza Diane' : 'Sam Nshuti',
      ),
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

// ============================================================================
// 5. ROOT MATERIAL APP + AUTH GATE (Layer 4: screens/)
// ============================================================================

class BabyCareApp extends StatelessWidget {
  const BabyCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BabyCare EPI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.surface,
          error: AppColors.lateRed,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          centerTitle: false,
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: AppColors.surface,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.cardBorder),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.cardBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.cardBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
        ),
      ),
      builder: (context, child) => _PhoneDeviceFrame(child: child!),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<MockUser?>(
      stream: FirebaseBackend.instance.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData &&
            FirebaseBackend.instance.currentUser == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data ?? FirebaseBackend.instance.currentUser;
        if (user == null) {
          return const LoginScreen();
        }
        return ChangeNotifierProvider<BabyState>(
          key: ValueKey(user.uid),
          create: (_) => BabyState(BabyRepository(user), PhotoRepository()),
          child: const HomeShell(),
        );
      },
    );
  }
}

// ============================================================================
// 6. SCREEN 01: FIREBASE AUTHENTICATION (Sign In & Register)
// ============================================================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isSignUp = false;
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController(text: 'sam@gmail.com');
  final _passCtrl = TextEditingController(text: 'password123');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_isSignUp) {
        await FirebaseBackend.instance.createUser(
          name: _nameCtrl.text,
          email: _emailCtrl.text,
          password: _passCtrl.text,
        );
      } else {
        await FirebaseBackend.instance.signIn(
          email: _emailCtrl.text,
          password: _passCtrl.text,
        );
      }
    } on MockFirebaseAuthException catch (e) {
      setState(() => _error = _friendlyError(e.code));
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _friendlyError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'An account with this email already exists. Sign in instead.';
      case 'user-not-found':
      case 'wrong-password':
        return 'Wrong email or password.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      default:
        return 'Authentication failed ($code).';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryDark],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.28),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.child_care_rounded,
                        size: 42,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'BabyCare EPI',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Cloud Firestore · Firebase Authentication',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Sign In / Register Mode Switcher
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _isSignUp = false;
                              _error = null;
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: !_isSignUp ? Colors.white : Colors.transparent,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Text(
                                'Sign In',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: !_isSignUp
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _isSignUp = true;
                              _error = null;
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _isSignUp ? Colors.white : Colors.transparent,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Text(
                                'Register',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: _isSignUp
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (_error != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.lateSoft,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.lateRed.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline,
                              color: AppColors.lateRed, size: 19),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _error!,
                              style: const TextStyle(
                                color: AppColors.lateRed,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (_isSignUp) ...[
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Caregiver Full Name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter your full name'
                          : null,
                    ),
                    const SizedBox(height: 12),
                  ],

                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (v) {
                      final email = (v ?? '').trim();
                      if (email.isEmpty || !email.contains('@')) {
                        return 'Enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility_off : Icons.visibility,
                          size: 20,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) => (v == null || v.length < 6)
                        ? 'At least 6 characters'
                        : null,
                  ),
                  const SizedBox(height: 22),

                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _busy
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _isSignUp ? 'Create Parent Account' : 'Sign In',
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 7. HOME SHELL & NAVIGATION + ERROR / EMPTY STATES
// ============================================================================

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  void _goTab(int index) => setState(() => _tab = index);

  @override
  Widget build(BuildContext context) {
    final babyState = context.watch<BabyState>();

    if (babyState.error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('BabyCare EPI',
              style: TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => FirebaseBackend.instance.signOut(),
            ),
          ],
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: const BoxDecoration(
                    color: AppColors.lateSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.gpp_bad_rounded,
                      size: 46, color: AppColors.lateRed),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Firestore Access Denied',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  babyState.error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () {
                    FirebaseBackend.instance.toggleRuleViolation();
                  },
                  icon: const Icon(Icons.lock_open_rounded, size: 18),
                  label: const Text('Restore Security Rules Access'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (babyState.loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (babyState.activeChild == null) {
      return _NoChildOnboardingScreen(state: babyState);
    }

    final pages = [
      DashboardScreen(onNavigateTab: _goTab),
      const VaccineScheduleScreen(),
      const GrowthTrackerScreen(),
      const MilestonesScreen(),
      const FamilySharingScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.cardBorder)),
        ),
        child: BottomNavigationBar(
          currentIndex: _tab,
          onTap: _goTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.vaccines_outlined),
              activeIcon: Icon(Icons.vaccines_rounded),
              label: 'Vaccines',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.show_chart_rounded),
              activeIcon: Icon(Icons.ssid_chart_rounded),
              label: 'Growth',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.star_outline_rounded),
              activeIcon: Icon(Icons.star_rounded),
              label: 'Milestones',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.group_outlined),
              activeIcon: Icon(Icons.group_rounded),
              label: 'Family',
            ),
          ],
        ),
      ),
    );
  }
}

class _NoChildOnboardingScreen extends StatelessWidget {
  const _NoChildOnboardingScreen({required this.state});
  final BabyState state;

  void _promptJoinCode(BuildContext context) {
    final codeCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Join Co-Parent Family'),
        content: TextField(
          controller: codeCtrl,
          decoration: const InputDecoration(
            labelText: 'Enter Family Share Code',
            hintText: 'e.g. BABY-9824',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final ok = await state.joinByShareCode(codeCtrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
              if (!ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('No child found with that Share Code.'),
                    backgroundColor: AppColors.lateRed,
                  ),
                );
              }
            },
            child: const Text('Link Profile'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, ${state.currentUser.displayName}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseBackend.instance.signOut(),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.child_care_rounded,
                    size: 52, color: AppColors.primary),
              ),
              const SizedBox(height: 18),
              const Text(
                'No Child Profile Linked Yet',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Create your baby\'s Rwanda EPI immunization profile or enter a co-parent Share Code to sync live.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider.value(
                          value: state,
                          child: const ChildProfileScreen(),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add Baby Profile'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _promptJoinCode(context),
                  icon: const Icon(Icons.qr_code_rounded),
                  label: const Text('Join with Partner Share Code'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 8. SCREEN 03: DASHBOARD HOME SCREEN
// ============================================================================

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onNavigateTab});
  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BabyState>();
    final child = state.activeChild!;
    final nextVac = state.nextUpcomingVaccine;
    final latest = state.latestGrowth;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.child_care,
                  color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'BabyCare EPI',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  Text(
                    state.currentUser.email,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AppColors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_sync_outlined, size: 21),
            tooltip: 'Simulate Live Co-Parent Firestore Update',
            onPressed: () async {
              await state.simulateCoParentCloudUpdate();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      '⚡ Live Sync: New checkup arrived from Co-Parent via Cloud Firestore!',
                    ),
                    backgroundColor: AppColors.doneGreen,
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
          ),
          IconButton(
            icon: Icon(
              FirebaseBackend.instance.rulesViolated
                  ? Icons.lock_rounded
                  : Icons.lock_open_rounded,
              size: 20,
            ),
            tooltip: 'Test Firestore Security Rules',
            onPressed: () => FirebaseBackend.instance.toggleRuleViolation(),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, size: 20),
            tooltip: 'Sign Out',
            onPressed: () => FirebaseBackend.instance.signOut(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // Hero Child Card
          Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChangeNotifierProvider.value(
                      value: state,
                      child: ChildProfileScreen(initialChild: child),
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 27,
                          backgroundColor: AppColors.primarySoft,
                          backgroundImage: child.photoUrl != null
                              ? NetworkImage(child.photoUrl!)
                              : null,
                          child: child.photoUrl == null
                              ? Icon(
                                  child.gender == 'Female'
                                      ? Icons.face_3_rounded
                                      : Icons.face_rounded,
                                  size: 32,
                                  color: AppColors.primary,
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 13,
                            height: 13,
                            decoration: BoxDecoration(
                              color: AppColors.doneGreen,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  child.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16.5,
                                    color: AppColors.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primarySoft,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  child.bloodGroup,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${child.formattedAge} • Born ${formatDate(child.dateOfBirth)}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'EPI Card: ${child.clinicCardNumber}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.edit_outlined,
                        size: 19, color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Upcoming Vaccine Banner
          if (nextVac != null) ...[
            Builder(
              builder: (context) {
                final target = nextVac.targetDate(child.dateOfBirth);
                final daysLeft = target.difference(DateTime.now()).inDays;
                final isDueSoon = daysLeft <= 14;
                final dueText = daysLeft <= 0
                    ? 'Due Today'
                    : 'Due in $daysLeft days';

                return Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: isDueSoon
                        ? AppColors.dueSoonSoft
                        : AppColors.secondarySoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDueSoon
                          ? AppColors.dueSoonAmber
                          : AppColors.secondary,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDueSoon
                              ? AppColors.dueSoonAmber
                              : AppColors.secondary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.vaccines_rounded,
                            color: Colors.white, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Next: ${nextVac.name} ($dueText)',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                                color: isDueSoon
                                    ? const Color(0xFF92400E)
                                    : const Color(0xFF1E40AF),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${nextVac.ageLabel} dose • ${formatDate(target)}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => onNavigateTab(1),
                        child: const Text('View',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
          ],

          // 2x2 Summary Cards
          Row(
            children: [
              Expanded(
                child: _DashboardMetricCard(
                  title: 'Current Weight',
                  value:
                      '${(latest?.weight ?? child.birthWeight).toStringAsFixed(1)} kg',
                  subtitle: 'WHO 50th Percentile',
                  subtitleColor: AppColors.doneGreen,
                  icon: Icons.monitor_weight_outlined,
                  iconColor: AppColors.primary,
                  onTap: () => onNavigateTab(2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DashboardMetricCard(
                  title: 'Current Height',
                  value:
                      '${(latest?.height ?? child.birthHeight).toStringAsFixed(1)} cm',
                  subtitle: 'Healthy trajectory',
                  subtitleColor: AppColors.doneGreen,
                  icon: Icons.height_rounded,
                  iconColor: AppColors.secondary,
                  onTap: () => onNavigateTab(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _DashboardMetricCard(
                  title: 'EPI Vaccines',
                  value: '${state.doneVaccinesCount} / ${state.vaccines.length}',
                  subtitle: '${state.dueVaccinesCount} due soon',
                  subtitleColor: AppColors.primary,
                  icon: Icons.verified_user_outlined,
                  iconColor: AppColors.doneGreen,
                  onTap: () => onNavigateTab(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DashboardMetricCard(
                  title: 'Milestones',
                  value:
                      '${state.completedMilestonesCount} / ${state.milestones.length}',
                  subtitle: 'Stages achieved',
                  subtitleColor: AppColors.secondary,
                  icon: Icons.star_outline_rounded,
                  iconColor: AppColors.dueSoonAmber,
                  onTap: () => onNavigateTab(3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Co-Parent Sync Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.sync_rounded,
                    size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Shared live with ${state.caregivers.length} caregivers • Code ${child.shareCode}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => onNavigateTab(4),
                  child: const Text(
                    'Manage',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          const Text(
            'Quick Actions',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _QuickActionTile(
                  icon: Icons.add_chart_rounded,
                  label: 'Log Growth',
                  color: AppColors.primary,
                  onTap: () => onNavigateTab(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickActionTile(
                  icon: Icons.vaccines_outlined,
                  label: 'EPI Doses',
                  color: AppColors.secondary,
                  onTap: () => onNavigateTab(1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickActionTile(
                  icon: Icons.picture_as_pdf_outlined,
                  label: 'Clinic PDF',
                  color: const Color(0xFF8B5CF6),
                  onTap: () => onNavigateTab(3),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickActionTile(
                  icon: Icons.person_add_alt_1_outlined,
                  label: 'Add Baby',
                  color: AppColors.dueSoonAmber,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider.value(
                          value: state,
                          child: const ChildProfileScreen(),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DashboardMetricCard extends StatelessWidget {
  const _DashboardMetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.subtitleColor,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  final String title;
  final String value;
  final String subtitle;
  final Color subtitleColor;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textSecondary)),
                  Icon(icon, size: 17, color: iconColor),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: subtitleColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          children: [
            Icon(icon, size: 21, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 9. SCREEN 02: CHILD PROFILE FORM (+ CLOUDINARY PHOTO UPLOAD)
// ============================================================================

class ChildProfileScreen extends StatefulWidget {
  const ChildProfileScreen({super.key, this.initialChild});
  final ChildProfile? initialChild;

  @override
  State<ChildProfileScreen> createState() => _ChildProfileScreenState();
}

class _ChildProfileScreenState extends State<ChildProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _heightCtrl;
  late final TextEditingController _allergiesCtrl;

  late String _gender;
  late DateTime _dob;
  late String _bloodGroup;
  String? _photoUrl;
  bool _uploadingPhoto = false;
  bool _saving = false;

  static const _bloodGroups = ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'];

  @override
  void initState() {
    super.initState();
    final c = widget.initialChild;
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _weightCtrl = TextEditingController(text: c?.birthWeight.toString() ?? '3.3');
    _heightCtrl = TextEditingController(text: c?.birthHeight.toString() ?? '50.0');
    _allergiesCtrl =
        TextEditingController(text: c?.allergies ?? 'None known');
    _gender = c?.gender ?? 'Male';
    _dob = c?.dateOfBirth ?? DateTime.now().subtract(const Duration(days: 30));
    _bloodGroup = c?.bloodGroup ?? 'O+';
    _photoUrl = c?.photoUrl;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _allergiesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    setState(() => _uploadingPhoto = true);
    try {
      final url = await context.read<BabyState>().pickAndUploadPhoto();
      if (mounted) setState(() => _photoUrl = url);
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final state = context.read<BabyState>();
    final w = double.parse(_weightCtrl.text.trim());
    final h = double.parse(_heightCtrl.text.trim());

    try {
      if (widget.initialChild != null) {
        await state.updateChild(
          widget.initialChild!.copyWith(
            name: _nameCtrl.text.trim(),
            gender: _gender,
            dateOfBirth: _dob,
            birthWeight: w,
            birthHeight: h,
            bloodGroup: _bloodGroup,
            allergies: _allergiesCtrl.text.trim(),
            photoUrl: _photoUrl,
          ),
        );
      } else {
        await state.addChild(
          name: _nameCtrl.text.trim(),
          gender: _gender,
          dob: _dob,
          birthWeight: w,
          birthHeight: h,
          bloodGroup: _bloodGroup,
          allergies: _allergiesCtrl.text.trim(),
          photoUrl: _photoUrl,
        );
      }
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final weeks = (DateTime.now().difference(_dob).inDays / 7).floor();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialChild != null ? 'Edit Baby Profile' : 'Add Baby Profile',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: GestureDetector(
                  onTap: _uploadingPhoto ? null : _pickPhoto,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 44,
                        backgroundColor: AppColors.primarySoft,
                        backgroundImage:
                            _photoUrl != null ? NetworkImage(_photoUrl!) : null,
                        child: _uploadingPhoto
                            ? const CircularProgressIndicator(strokeWidth: 2)
                            : (_photoUrl == null
                                ? Icon(
                                    _gender == 'Female'
                                        ? Icons.face_3_rounded
                                        : Icons.face_rounded,
                                    size: 48,
                                    color: AppColors.primary,
                                  )
                                : null),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.photo_camera_rounded,
                              size: 15, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Tap avatar to upload baby photo (Cloudinary)',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
              const SizedBox(height: 18),

              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Baby Full Name *',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter baby\'s name' : null,
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => _gender = 'Male'),
                      icon: Icon(
                        Icons.male_rounded,
                        color: _gender == 'Male'
                            ? Colors.white
                            : AppColors.secondary,
                      ),
                      label: Text(
                        'Boy',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _gender == 'Male'
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: _gender == 'Male'
                            ? AppColors.secondary
                            : Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => _gender = 'Female'),
                      icon: Icon(
                        Icons.female_rounded,
                        color: _gender == 'Female'
                            ? Colors.white
                            : const Color(0xFFEC4899),
                      ),
                      label: Text(
                        'Girl',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _gender == 'Female'
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: _gender == 'Female'
                            ? const Color(0xFFEC4899)
                            : Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _dob,
                    firstDate: DateTime(2022),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) setState(() => _dob = picked);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Date of Birth',
                              style: TextStyle(
                                  fontSize: 11, color: AppColors.textSecondary)),
                          const SizedBox(height: 2),
                          Text(formatDate(_dob),
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$weeks Weeks Old',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _weightCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Birth Weight',
                        suffixText: 'kg',
                      ),
                      validator: (v) {
                        final n = double.tryParse(v ?? '');
                        if (n == null || n <= 0.5 || n > 10) return 'Invalid kg';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _heightCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Birth Length',
                        suffixText: 'cm',
                      ),
                      validator: (v) {
                        final n = double.tryParse(v ?? '');
                        if (n == null || n <= 25 || n > 75) return 'Invalid cm';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              const Text(
                'Blood Group',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _bloodGroups.map((bg) {
                  final sel = _bloodGroup == bg;
                  return ChoiceChip(
                    label: Text(bg),
                    selected: sel,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : AppColors.textPrimary,
                    ),
                    onSelected: (_) => setState(() => _bloodGroup = bg),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _allergiesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Known Allergies / Notes',
                  prefixIcon: Icon(Icons.medical_information_outlined),
                ),
              ),
              const SizedBox(height: 22),

              FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _saving
                      ? 'Saving to Cloud Firestore...'
                      : (widget.initialChild != null
                          ? 'Update Baby Profile'
                          : 'Save Baby Profile'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 10. SCREEN 04: RWANDA EPI VACCINE SCHEDULE SCREEN
// ============================================================================

class VaccineScheduleScreen extends StatelessWidget {
  const VaccineScheduleScreen({super.key});

  void _openMarkGivenSheet(
      BuildContext context, BabyState state, VaccineDose v) {
    DateTime givenDate = DateTime.now();
    final clinicCtrl =
        TextEditingController(text: 'CHUK Maternity & Pediatric Clinic');
    final batchCtrl = TextEditingController(text: 'LOT-RW-2026');
    final notesCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            top: 18,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Record Administered Dose',
                      style:
                          TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              Text(v.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: AppColors.primary)),
              Text('${v.diseaseTarget} • ${v.route}',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
              const Divider(height: 20),
              InkWell(
                onTap: () async {
                  final p = await showDatePicker(
                    context: ctx,
                    initialDate: givenDate,
                    firstDate: DateTime(2022),
                    lastDate: DateTime.now(),
                  );
                  if (p != null) setSheet(() => givenDate = p);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.cardBorder),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          size: 17, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Text('Date Given: ${formatDate(givenDate)}',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: clinicCtrl,
                decoration: const InputDecoration(
                  labelText: 'Health Center / Hospital',
                  prefixIcon: Icon(Icons.local_hospital_outlined, size: 19),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: batchCtrl,
                decoration: const InputDecoration(
                  labelText: 'Vaccine Batch / Lot Number',
                  prefixIcon: Icon(Icons.qr_code_2_rounded, size: 19),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Pediatric Notes (Optional)',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  await state.markVaccineGiven(
                    vaccineId: v.id,
                    date: givenDate,
                    clinic: clinicCtrl.text.trim().isEmpty
                        ? 'CHUK Clinic'
                        : clinicCtrl.text.trim(),
                    batch: batchCtrl.text.trim(),
                    notes: notesCtrl.text.trim(),
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${v.name} synced as DONE!'),
                        backgroundColor: AppColors.doneGreen,
                      ),
                    );
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.doneGreen,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                child: const Text('Confirm Vaccine Given',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openAddCustomSheet(BuildContext context, BabyState state) {
    final nameCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    final weeksCtrl = TextEditingController(text: '24');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 18,
          right: 18,
          top: 18,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Add Custom / Optional Vaccine',
                style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Vaccine Name (e.g. Influenza / Vitamin A)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: targetCtrl,
              decoration: const InputDecoration(
                labelText: 'Disease Protected Against',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: weeksCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Scheduled Age (Weeks)',
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final target = targetCtrl.text.trim();
                final wks = int.tryParse(weeksCtrl.text.trim()) ?? 24;
                if (name.isEmpty) return;
                await state.addCustomVaccine(
                  name: name,
                  target: target.isEmpty ? 'Supplemental Protection' : target,
                  dueAgeDays: wks * 7,
                  ageLabel: '$wks Weeks',
                  route: 'Intramuscular',
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Add to Schedule'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BabyState>();
    final child = state.activeChild!;
    final dob = child.dateOfBirth;
    final list = state.filteredVaccines;

    final grouped = <String, List<VaccineDose>>{};
    for (final v in list) {
      grouped.putIfAbsent(v.ageLabel, () => []).add(v);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Rwanda EPI Vaccines',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17.5),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ActionChip(
              avatar:
                  const Icon(Icons.add, size: 15, color: AppColors.primary),
              label: const Text(
                'Custom',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              backgroundColor: AppColors.primarySoft,
              side: BorderSide.none,
              onPressed: () => _openAddCustomSheet(context, state),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterPill(
                    label: 'All (${state.vaccines.length})',
                    selected: state.vaccineFilter == 'All',
                    activeColor: AppColors.primary,
                    onTap: () => state.setVaccineFilter('All'),
                  ),
                  const SizedBox(width: 6),
                  _FilterPill(
                    label: '✓ Done (${state.doneVaccinesCount})',
                    selected: state.vaccineFilter == 'Done',
                    activeColor: AppColors.doneGreen,
                    onTap: () => state.setVaccineFilter('Done'),
                  ),
                  const SizedBox(width: 6),
                  _FilterPill(
                    label: '⏰ Due (${state.dueVaccinesCount})',
                    selected: state.vaccineFilter == 'Due',
                    activeColor: AppColors.dueSoonAmber,
                    onTap: () => state.setVaccineFilter('Due'),
                  ),
                  const SizedBox(width: 6),
                  _FilterPill(
                    label: '⚠ Late (${state.lateVaccinesCount})',
                    selected: state.vaccineFilter == 'Late',
                    activeColor: AppColors.lateRed,
                    onTap: () => state.setVaccineFilter('Late'),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.cardBorder),
          Expanded(
            child: list.isEmpty
                ? const Center(
                    child: Text(
                      'No vaccines in this status filter.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: grouped.keys.length,
                    itemBuilder: (context, idx) {
                      final label = grouped.keys.elementAt(idx);
                      final doses = grouped[label]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(
                                top: 6, bottom: 8, left: 2),
                            child: Text(
                              label.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textSecondary,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          ...doses.map(
                            (dose) => _VaccineDoseCard(
                              dose: dose,
                              dob: dob,
                              onMarkGiven: () =>
                                  _openMarkGivenSheet(context, state, dose),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? activeColor : AppColors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? activeColor : AppColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _VaccineDoseCard extends StatelessWidget {
  const _VaccineDoseCard({
    required this.dose,
    required this.dob,
    required this.onMarkGiven,
  });

  final VaccineDose dose;
  final DateTime dob;
  final VoidCallback onMarkGiven;

  @override
  Widget build(BuildContext context) {
    final status = dose.statusFor(dob);
    final target = dose.targetDate(dob);

    Color borderCol = AppColors.cardBorder;
    Color circleBg = AppColors.pendingSoft;
    Color iconCol = AppColors.pendingGray;
    IconData icon = Icons.schedule_rounded;

    if (status == VaccineStatus.done) {
      circleBg = AppColors.doneSoft;
      iconCol = AppColors.doneGreen;
      icon = Icons.check_circle_rounded;
    } else if (status == VaccineStatus.dueSoon) {
      borderCol = AppColors.dueSoonAmber;
      circleBg = AppColors.dueSoonSoft;
      iconCol = AppColors.dueSoonAmber;
      icon = Icons.access_time_filled_rounded;
    } else if (status == VaccineStatus.late) {
      borderCol = AppColors.lateRed;
      circleBg = AppColors.lateSoft;
      iconCol = AppColors.lateRed;
      icon = Icons.warning_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderCol,
          width: (status == VaccineStatus.dueSoon || status == VaccineStatus.late)
              ? 1.5
              : 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: circleBg, shape: BoxShape.circle),
            child: Icon(icon, size: 18, color: iconCol),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dose.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  dose.diseaseTarget,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  status == VaccineStatus.done
                      ? 'Given: ${formatDate(dose.dateAdministered ?? target)} • ${dose.clinicName ?? 'EPI Clinic'}'
                      : 'Target: ${formatDate(target)}',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: status == VaccineStatus.dueSoon
                        ? const Color(0xFFB45309)
                        : AppColors.textMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (status == VaccineStatus.done)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.doneSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'DONE',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.doneGreen,
                ),
              ),
            )
          else if (status == VaccineStatus.dueSoon || status == VaccineStatus.late)
            FilledButton(
              onPressed: onMarkGiven,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                minimumSize: const Size(78, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Mark Given',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.pendingSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'PENDING',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.pendingGray,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ============================================================================
// 11. SCREEN 05: WHO GROWTH CURVES & MEASUREMENT LOGGING
// ============================================================================

class GrowthTrackerScreen extends StatelessWidget {
  const GrowthTrackerScreen({super.key});

  void _openLogSheet(BuildContext context, BabyState state) {
    DateTime date = DateTime.now();
    final weightCtrl = TextEditingController();
    final heightCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            top: 18,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Log Growth Checkup',
                        style: TextStyle(
                            fontSize: 16.5, fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final p = await showDatePicker(
                      context: ctx,
                      initialDate: date,
                      firstDate: DateTime(2022),
                      lastDate: DateTime.now(),
                    );
                    if (p != null) setSheet(() => date = p);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 11),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.cardBorder),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined,
                            size: 17, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text('Visit Date: ${formatDate(date)}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: weightCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Weight (kg) *',
                          hintText: '6.2',
                          suffixText: 'kg',
                        ),
                        validator: (v) {
                          final n = double.tryParse(v ?? '');
                          if (n == null || n <= 0.5 || n > 25) {
                            return 'Invalid';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: heightCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Height (cm) *',
                          hintText: '60.5',
                          suffixText: 'cm',
                        ),
                        validator: (v) {
                          final n = double.tryParse(v ?? '');
                          if (n == null || n <= 30 || n > 120) {
                            return 'Invalid';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Clinic / Pediatric Notes',
                    hintText: 'e.g. Healthy weight gain at CHUK',
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    await state.addGrowth(
                      date: date,
                      weight: double.parse(weightCtrl.text.trim()),
                      height: double.parse(heightCtrl.text.trim()),
                      notes: notesCtrl.text.trim().isEmpty
                          ? null
                          : notesCtrl.text.trim(),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  style:
                      FilledButton.styleFrom(backgroundColor: AppColors.primary),
                  child: const Text('Save Measurement',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BabyState>();
    final child = state.activeChild!;
    final isWeight = state.growthMetric == 'Weight';
    final latest = state.latestGrowth;
    final list = state.measurements;

    final whoCurves = isWeight
        ? WhoStandards.weightFor(child.gender)
        : WhoStandards.heightFor(child.gender);

    final actualPoints = list.map((r) {
      final m = (r.date.difference(child.dateOfBirth).inDays / 30.4375)
          .clamp(0.0, 12.0);
      return Offset(m, isWeight ? r.weight : r.height);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Growth & WHO Curves',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17.5),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_rounded,
                color: AppColors.primary, size: 27),
            tooltip: 'Log Measurement',
            onPressed: () => _openLogSheet(context, state),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          // Metric Switcher
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => state.setGrowthMetric('Weight'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isWeight
                            ? AppColors.primarySoft
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        'Weight (kg)',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                          color: isWeight
                              ? AppColors.primaryDark
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => state.setGrowthMetric('Height'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: !isWeight
                            ? AppColors.primarySoft
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        'Height (cm)',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                          color: !isWeight
                              ? AppColors.primaryDark
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          if (latest != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isWeight ? 'Current Weight' : 'Current Height',
                          style: const TextStyle(
                              fontSize: 11.5, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isWeight
                              ? '${latest.weight.toStringAsFixed(1)} kg'
                              : '${latest.height.toStringAsFixed(1)} cm',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isWeight
                              ? '+${state.weightDelta.toStringAsFixed(1)} kg since previous visit'
                              : '+${state.heightDelta.toStringAsFixed(1)} cm since previous visit',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.doneGreen,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppColors.doneSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        children: [
                          Text(
                            '50th %ile',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                              color: AppColors.doneGreen,
                            ),
                          ),
                          Text(
                            'WHO Normal',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.doneGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // WHO Chart Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isWeight
                            ? 'WHO Weight-for-Age (0–12m)'
                            : 'WHO Length-for-Age (0–12m)',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      Row(
                        children: [
                          _DotLegend(
                              color: AppColors.actualMeasurement,
                              label: child.name.split(' ').first),
                          const SizedBox(width: 8),
                          const _DotLegend(
                              color: AppColors.primary, label: 'WHO P50'),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 195,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _WhoChartPainter(
                        whoPoints: whoCurves,
                        actualPoints: actualPoints,
                        minY: isWeight ? 2.0 : 45.0,
                        maxY: isWeight ? 12.5 : 82.0,
                        yStep: isWeight ? 2.0 : 10.0,
                        unit: isWeight ? 'kg' : 'cm',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Measurement History',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5)),
              Text('${list.length} visits',
                  style: const TextStyle(
                      fontSize: 11.5, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 8),

          ...list.reversed.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  dense: true,
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.scale_rounded,
                        color: AppColors.primary, size: 18),
                  ),
                  title: Text(
                    '${item.weight.toStringAsFixed(1)} kg  •  ${item.height.toStringAsFixed(1)} cm',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13.5),
                  ),
                  subtitle: Text(
                    '${formatDate(item.date)}${item.notes != null ? ' • ${item.notes}' : ''}',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline,
                        size: 19, color: AppColors.textMuted),
                    onPressed: () async {
                      await state.deleteGrowth(item);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Measurement deleted'),
                            action: SnackBarAction(
                              label: 'Undo',
                              onPressed: () => state.restoreGrowth(item),
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DotLegend extends StatelessWidget {
  const _DotLegend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label,
            style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _WhoChartPainter extends CustomPainter {
  _WhoChartPainter({
    required this.whoPoints,
    required this.actualPoints,
    required this.minY,
    required this.maxY,
    required this.yStep,
    required this.unit,
  });

  final List<WhoPoint> whoPoints;
  final List<Offset> actualPoints;
  final double minY;
  final double maxY;
  final double yStep;
  final String unit;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 32.0;
    const bottomPad = 22.0;
    const topPad = 8.0;
    const rightPad = 8.0;

    final chartW = size.width - leftPad - rightPad;
    final chartH = size.height - topPad - bottomPad;

    Offset mapPt(double month, double val) {
      final x = leftPad + (month / 12.0) * chartW;
      final normY = ((val - minY) / (maxY - minY)).clamp(0.0, 1.0);
      final y = topPad + chartH * (1.0 - normY);
      return Offset(x, y);
    }

    final gridPaint = Paint()
      ..color = AppColors.cardBorder
      ..strokeWidth = 1;

    // Horizontal grid + Y labels
    for (double yVal = minY; yVal <= maxY; yVal += yStep) {
      final pt = mapPt(0, yVal);
      canvas.drawLine(Offset(leftPad, pt.dy), Offset(size.width - rightPad, pt.dy), gridPaint);
      final tp = TextPainter(
        text: TextSpan(
          text: '${yVal.toInt()}',
          style: const TextStyle(fontSize: 9.5, color: AppColors.textMuted),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(leftPad - tp.width - 5, pt.dy - tp.height / 2));
    }

    // Vertical grid + X labels (0m..12m)
    for (int m = 0; m <= 12; m += 2) {
      final pt = mapPt(m.toDouble(), minY);
      canvas.drawLine(Offset(pt.dx, topPad), Offset(pt.dx, topPad + chartH), gridPaint);
      final tp = TextPainter(
        text: TextSpan(
          text: '${m}m',
          style: const TextStyle(fontSize: 9.5, color: AppColors.textMuted),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pt.dx - tp.width / 2, topPad + chartH + 5));
    }

    // Shaded normal zone between P3 and P97
    final bandPath = Path();
    for (int i = 0; i < whoPoints.length; i++) {
      final pt = mapPt(whoPoints[i].month, whoPoints[i].p97);
      if (i == 0) {
        bandPath.moveTo(pt.dx, pt.dy);
      } else {
        bandPath.lineTo(pt.dx, pt.dy);
      }
    }
    for (int i = whoPoints.length - 1; i >= 0; i--) {
      final pt = mapPt(whoPoints[i].month, whoPoints[i].p3);
      bandPath.lineTo(pt.dx, pt.dy);
    }
    bandPath.close();
    canvas.drawPath(
      bandPath,
      Paint()..color = AppColors.primary.withValues(alpha: 0.09),
    );

    // Draw P97 and P3 boundary lines
    final boundPaint = Paint()
      ..color = AppColors.textMuted.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final p97Path = Path();
    final p3Path = Path();
    final p50Path = Path();
    for (int i = 0; i < whoPoints.length; i++) {
      final a = mapPt(whoPoints[i].month, whoPoints[i].p97);
      final b = mapPt(whoPoints[i].month, whoPoints[i].p3);
      final c = mapPt(whoPoints[i].month, whoPoints[i].p50);
      if (i == 0) {
        p97Path.moveTo(a.dx, a.dy);
        p3Path.moveTo(b.dx, b.dy);
        p50Path.moveTo(c.dx, c.dy);
      } else {
        p97Path.lineTo(a.dx, a.dy);
        p3Path.lineTo(b.dx, b.dy);
        p50Path.lineTo(c.dx, c.dy);
      }
    }
    canvas.drawPath(p97Path, boundPaint);
    canvas.drawPath(p3Path, boundPaint);
    canvas.drawPath(
      p50Path,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    // Draw actual child curve + dots
    if (actualPoints.isNotEmpty) {
      final actualPath = Path();
      for (int i = 0; i < actualPoints.length; i++) {
        final pt = mapPt(actualPoints[i].dx, actualPoints[i].dy);
        if (i == 0) {
          actualPath.moveTo(pt.dx, pt.dy);
        } else {
          actualPath.lineTo(pt.dx, pt.dy);
        }
      }
      canvas.drawPath(
        actualPath,
        Paint()
          ..color = AppColors.actualMeasurement
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8,
      );

      for (final raw in actualPoints) {
        final pt = mapPt(raw.dx, raw.dy);
        canvas.drawCircle(pt, 5.0, Paint()..color = Colors.white);
        canvas.drawCircle(pt, 3.8, Paint()..color = AppColors.actualMeasurement);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WhoChartPainter oldDelegate) => true;
}

// ============================================================================
// 12. SCREEN 07 & 08: MILESTONES + PRINTABLE RWANDA EPI CLINIC PDF PREVIEW
// ============================================================================

class MilestonesScreen extends StatefulWidget {
  const MilestonesScreen({super.key});

  @override
  State<MilestonesScreen> createState() => _MilestonesScreenState();
}

class _MilestonesScreenState extends State<MilestonesScreen> {
  int _selectedMonth = 2;
  static const _ages = [2, 4, 6, 9];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BabyState>();
    final all = state.milestones;
    final filtered =
        all.where((m) => m.expectedAgeMonths == _selectedMonth).toList();
    final done = state.completedMilestonesCount;
    final pct = all.isEmpty ? 0.0 : done / all.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Milestones & Clinic PDF',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17.5),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          // Printable Clinic Summary PDF Hero Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.picture_as_pdf_rounded,
                          color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rwanda EPI Clinic Summary PDF',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14.5,
                            ),
                          ),
                          Text(
                            'Official printable pediatric immunization & growth card',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChangeNotifierProvider.value(
                            value: state,
                            child: const ClinicPdfPreviewScreen(),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.print_rounded, size: 18),
                    label: const Text(
                      'Preview & Print Clinic Summary PDF',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primaryDark,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Developmental Progress',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13.5)),
                      Text(
                        '$done of ${all.length} achieved',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: pct,
                      minHeight: 8,
                      backgroundColor: AppColors.background,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _ages.map((m) {
                final sel = _selectedMonth == m;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('$m Months'),
                    selected: sel,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : AppColors.textPrimary,
                    ),
                    onSelected: (_) => setState(() => _selectedMonth = m),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),

          ...filtered.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                color: m.isCompleted ? const Color(0xFFF0FDF4) : Colors.white,
                child: CheckboxListTile(
                  value: m.isCompleted,
                  activeColor: AppColors.primary,
                  title: Text(
                    m.title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      decoration:
                          m.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.secondarySoft,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            m.category,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.secondary,
                            ),
                          ),
                        ),
                        if (m.completedDate != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            'Done ${formatDate(m.completedDate!)}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: AppColors.doneGreen,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  onChanged: (_) => state.toggleMilestone(m.id),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ClinicPdfPreviewScreen extends StatelessWidget {
  const ClinicPdfPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BabyState>();
    final child = state.activeChild!;
    final given = state.vaccines.where((v) => v.isGiven).toList();
    final upcoming = state.vaccines.where((v) => !v.isGiven).take(4).toList();
    final growth = state.measurements;

    return Scaffold(
      backgroundColor: const Color(0xFFE2E8F0),
      appBar: AppBar(
        title: const Text('Clinic PDF Certificate',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.5)),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_rounded, color: AppColors.primary),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Saved BabyCare_EPI_${child.name.replaceAll(' ', '_')}.pdf',
                  ),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x22000000), blurRadius: 12, offset: Offset(0, 4)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'REPUBLIC OF RWANDA • MINISTRY OF HEALTH',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'EPI Child Health & Immunization Summary',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
              Text(
                'Card No: ${child.clinicCardNumber}  •  Issued: ${formatDate(DateTime.now())}',
                style:
                    const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
              ),
              const Divider(height: 18, thickness: 1.5, color: AppColors.primary),

              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Child: ${child.name} (${child.gender})',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 2),
                    Text(
                      'DOB: ${formatDate(child.dateOfBirth)} (${child.formattedAge})  •  Blood: ${child.bloodGroup}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    Text(
                      'Birth: ${child.birthWeight} kg / ${child.birthHeight} cm  •  Allergies: ${child.allergies}',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              Text(
                '1. Completed Immunizations (${given.length} Doses)',
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: AppColors.primaryDark),
              ),
              const SizedBox(height: 6),
              ...given.map(
                (v) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text('✓ ${v.name} (${v.ageLabel})',
                            style: const TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w600)),
                      ),
                      Text(
                        formatDate(v.dateAdministered ?? DateTime.now()),
                        style: const TextStyle(
                            fontSize: 10.5, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              const Text(
                '2. Next Scheduled EPI Doses',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: AppColors.primaryDark),
              ),
              const SizedBox(height: 6),
              ...upcoming.map(
                (v) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text('• ${v.name} (${v.ageLabel})',
                            style: const TextStyle(fontSize: 11)),
                      ),
                      Text(
                        formatDate(v.targetDate(child.dateOfBirth)),
                        style: const TextStyle(
                            fontSize: 10.5, color: AppColors.dueSoonAmber),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              const Text(
                '3. Growth Checkup History',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: AppColors.primaryDark),
              ),
              const SizedBox(height: 6),
              ...growth.map(
                (g) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(formatDate(g.date),
                          style: const TextStyle(fontSize: 11)),
                      Text(
                        '${g.weight.toStringAsFixed(1)} kg  /  ${g.height.toStringAsFixed(1)} cm',
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Divider(),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Verified Digital EPI Record',
                      style:
                          TextStyle(fontSize: 9.5, color: AppColors.textMuted)),
                  Text('Official Clinic Stamp',
                      style: TextStyle(
                          fontSize: 9.5, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 13. SCREEN 06: CO-PARENT & SHARED FAMILY ACCESS SCREEN
// ============================================================================

class FamilySharingScreen extends StatelessWidget {
  const FamilySharingScreen({super.key});

  void _openInviteSheet(BuildContext context, BabyState state) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    String role = 'Father';
    String permission = 'Editor';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            top: 18,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Invite Co-Parent / Caregiver',
                  style:
                      TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Caregiver Name *',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address *',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                children: ['Mother', 'Father', 'Guardian', 'Nurse'].map((r) {
                  return ChoiceChip(
                    label: Text(r),
                    selected: role == r,
                    selectedColor: AppColors.primarySoft,
                    onSelected: (_) => setSheet(() => role = r),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: ['Editor', 'Viewer'].map((p) {
                  return ChoiceChip(
                    label: Text(p),
                    selected: permission == p,
                    selectedColor: AppColors.secondarySoft,
                    onSelected: (_) => setSheet(() => permission = p),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty ||
                      emailCtrl.text.trim().isEmpty) {
                    return;
                  }
                  await state.inviteCaregiver(
                    name: nameCtrl.text.trim(),
                    email: emailCtrl.text.trim(),
                    role: role,
                    permission: permission,
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                child: const Text('Grant Shared Cloud Access'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BabyState>();
    final child = state.activeChild!;
    final caregivers = state.caregivers;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Co-Parent & Family Sync',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17.5),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: AppColors.primarySoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.qr_code_2_rounded,
                        size: 40, color: AppColors.primary),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${child.name}\'s Family Sync Code',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15.5),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Both parents share live vaccine & growth records in Cloud Firestore using this code.',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary, width: 1.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          child.shareCode,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.2,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(width: 10),
                        IconButton(
                          icon: const Icon(Icons.copy_rounded,
                              size: 19, color: AppColors.primary),
                          onPressed: () {
                            Clipboard.setData(
                                ClipboardData(text: child.shareCode));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Share code copied!')),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Connected Caregivers',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5)),
              TextButton.icon(
                onPressed: () => _openInviteSheet(context, state),
                icon: const Icon(Icons.person_add_alt_1, size: 17),
                label: const Text('Invite'),
              ),
            ],
          ),
          const SizedBox(height: 6),

          ...caregivers.map((cg) {
            final isMe = cg.uid == state.currentUser.uid;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        isMe ? AppColors.primarySoft : AppColors.secondarySoft,
                    child: Text(
                      cg.name.substring(0, 1).toUpperCase(),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isMe ? AppColors.primary : AppColors.secondary,
                      ),
                    ),
                  ),
                  title: Row(
                    children: [
                      Flexible(
                        child: Text(
                          cg.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13.5),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isMe) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const Text(
                            'YOU',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  subtitle: Text(
                    '${cg.role} • ${cg.permission} • ${cg.email}',
                    style: const TextStyle(
                        fontSize: 11.5, color: AppColors.textSecondary),
                  ),
                  trailing: !isMe
                      ? IconButton(
                          icon: const Icon(Icons.remove_circle_outline,
                              size: 19, color: AppColors.lateRed),
                          onPressed: () => state.removeCaregiver(cg.uid),
                        )
                      : null,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ============================================================================
// 14. EXACT DARTPAD PHONE DEVICE FRAME SIMULATOR (390 × 820)
// ============================================================================

class _PhoneDeviceFrame extends StatelessWidget {
  const _PhoneDeviceFrame({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 440;
        return Container(
          color: const Color(0xFF1E1E28),
          alignment: Alignment.center,
          padding: compact
              ? const EdgeInsets.all(4)
              : const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              width: 390,
              height: 820,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(48),
            border: Border.all(color: const Color(0xFF2C2F38), width: 9),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 35,
                spreadRadius: 2,
                offset: Offset(0, 15),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(39),
            child: Stack(
              children: [
                MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    size: const Size(390, 820),
                    padding: const EdgeInsets.only(top: 36, bottom: 18),
                  ),
                  child: SizedBox(width: 390, height: 820, child: child),
                ),

                // Top Status Bar + Dynamic Island
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '09:41',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          Container(
                            width: 85,
                            height: 20,
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          const Row(
                            children: [
                              Icon(Icons.signal_cellular_4_bar,
                                  size: 13, color: Colors.black),
                              SizedBox(width: 4),
                              Icon(Icons.wifi, size: 13, color: Colors.black),
                              SizedBox(width: 4),
                              Icon(Icons.battery_full,
                                  size: 15, color: Colors.black),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Bottom Home Indicator
                Positioned(
                  bottom: 6,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: Center(
                      child: Container(
                        width: 120,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.black38,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
      },
    );
  }
}
