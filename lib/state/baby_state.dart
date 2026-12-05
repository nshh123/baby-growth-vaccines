import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/caregiver_member.dart';
import '../models/child_profile.dart';
import '../models/growth_record.dart';
import '../models/milestone_item.dart';
import '../models/vaccine_dose.dart';
import '../repositories/auth_repository.dart';
import '../repositories/baby_repository.dart';
import '../repositories/photo_repository.dart';

class BabyState extends ChangeNotifier {
  BabyState(this._repo, this._photos) {
    debugPrint('BabyState brain initialized for ${_repo.user.email}');
    _subscription = _repo.watchFamily().listen(
      (bundle) {
        _children = bundle.children;
        _vaccinesByChild = bundle.vaccinesByChild;
        _growthByChild = bundle.growthByChild;
        _milestonesByChild = bundle.milestonesByChild;
        _caregiversByChild = bundle.caregiversByChild;

        if (_children.isNotEmpty) {
          final exists = _children.any((c) => c.id == _activeChildId);
          if (!exists) _activeChildId = _children.first.id;
        } else {
          _activeChildId = null;
        }
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _loading = false;
        _error = 'Could not load family health records.\n$e';
        notifyListeners();
      },
    );
  }

  final BabyRepository _repo;
  final PhotoRepository _photos;
  StreamSubscription<FamilyBundle>? _subscription;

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
  AppUser get currentUser => _repo.user;
  List<ChildProfile> get children => _children;
  String get vaccineFilter => _vaccineFilter;
  String get growthMetric => _growthMetric;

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

  // Computed properties (never stored, derived dynamically)
  int get doneVaccinesCount {
    final c = activeChild;
    if (c == null) return 0;
    return vaccines
        .where((v) => v.statusFor(c.dateOfBirth) == VaccineStatus.done)
        .length;
  }

  int get dueVaccinesCount {
    final c = activeChild;
    if (c == null) return 0;
    return vaccines
        .where((v) => v.statusFor(c.dateOfBirth) == VaccineStatus.dueSoon)
        .length;
  }

  int get lateVaccinesCount {
    final c = activeChild;
    if (c == null) return 0;
    return vaccines
        .where((v) => v.statusFor(c.dateOfBirth) == VaccineStatus.late)
        .length;
  }

  List<VaccineDose> get filteredVaccines {
    final c = activeChild;
    if (c == null) return [];
    if (_vaccineFilter == 'All') return vaccines;
    return vaccines.where((v) {
      final status = v.statusFor(c.dateOfBirth);
      if (_vaccineFilter == 'Done') return status == VaccineStatus.done;
      if (_vaccineFilter == 'Due') return status == VaccineStatus.dueSoon;
      if (_vaccineFilter == 'Late') return status == VaccineStatus.late;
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

  void selectChild(String childId) {
    _activeChildId = childId;
    notifyListeners();
  }

  void setVaccineFilter(String filter) {
    _vaccineFilter = filter;
    notifyListeners();
  }

  void setGrowthMetric(String metric) {
    _growthMetric = metric;
    notifyListeners();
  }

  Future<String> uploadPhoto(File photo) => _photos.upload(photo);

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
    final id = await _repo.addChild(
      name: name,
      gender: gender,
      dob: dob,
      birthWeight: birthWeight,
      birthHeight: birthHeight,
      bloodGroup: bloodGroup,
      allergies: allergies,
      photoUrl: photoUrl,
    );
    _activeChildId = id;
    notifyListeners();
  }

  Future<void> updateChild(ChildProfile updated) => _repo.updateChild(updated);

  Future<bool> joinByShareCode(String shareCode) =>
      _repo.joinByShareCode(shareCode);

  Future<void> markVaccineGiven({
    required String vaccineId,
    required DateTime dateAdministered,
    required String clinicName,
    String? batchNumber,
    String? notes,
  }) async {
    if (activeChild == null) return;
    await _repo.markVaccineGiven(
      childId: activeChild!.id,
      vaccineId: vaccineId,
      dateAdministered: dateAdministered,
      clinicName: clinicName,
      batchNumber: batchNumber,
      notes: notes,
    );
  }

  Future<void> addCustomVaccine({
    required String name,
    required String diseaseTarget,
    required int dueAgeDays,
    required String ageLabel,
    required String route,
    String? notes,
  }) async {
    if (activeChild == null) return;
    await _repo.addCustomVaccine(
      childId: activeChild!.id,
      name: name,
      diseaseTarget: diseaseTarget,
      dueAgeDays: dueAgeDays,
      ageLabel: ageLabel,
      route: route,
      notes: notes,
    );
  }

  Future<void> addGrowth({
    required DateTime date,
    required double weight,
    required double height,
    double? headCircumference,
    String? notes,
  }) async {
    if (activeChild == null) return;
    await _repo.addGrowthRecord(
      activeChild!.id,
      GrowthRecord(
        id: 'gr_${DateTime.now().millisecondsSinceEpoch}',
        date: date,
        weight: weight,
        height: height,
        headCircumference: headCircumference,
        notes: notes,
        loggedBy: currentUser.displayName,
      ),
    );
  }

  Future<void> deleteGrowth(GrowthRecord record) async {
    if (activeChild == null) return;
    await _repo.deleteGrowthRecord(activeChild!.id, record.id);
  }

  Future<void> restoreGrowth(GrowthRecord record) async {
    if (activeChild == null) return;
    await _repo.addGrowthRecord(activeChild!.id, record);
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

  Future<void> removeCaregiver(String caregiverUid) async {
    if (activeChild == null) return;
    await _repo.removeCaregiver(activeChild!.id, caregiverUid);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
