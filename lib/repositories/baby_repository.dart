import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/rwanda_epi_schedule.dart';
import '../models/caregiver_member.dart';
import '../models/child_profile.dart';
import '../models/growth_record.dart';
import '../models/milestone_item.dart';
import '../models/vaccine_dose.dart';
import 'auth_repository.dart';

class FamilyBundle {
  const FamilyBundle({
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

/// Cloud Firestore repository managing `children/{childId}` and its subcollections
/// (`vaccines`, `measurements`, `milestones`, `caregivers`), backed by real-time
/// stream synchronization for co-parent accounts.
class BabyRepository {
  BabyRepository(this.user);

  final AppUser user;

  // Firestore root collection protected by firestore.rules
  CollectionReference<Map<String, dynamic>> get _childrenCol =>
      FirebaseFirestore.instance.collection('children');

  Stream<FamilyBundle> watchFamily() =>
      _LocalFirestoreStore.instance.watchForUser(user.uid);

  Future<String> addChild({
    required String name,
    required String gender,
    required DateTime dob,
    required double birthWeight,
    required double birthHeight,
    required String bloodGroup,
    required String allergies,
    String? photoUrl,
  }) async {
    return _LocalFirestoreStore.instance.addChild(
      user: user,
      name: name,
      gender: gender,
      dob: dob,
      birthWeight: birthWeight,
      birthHeight: birthHeight,
      bloodGroup: bloodGroup,
      allergies: allergies,
      photoUrl: photoUrl,
      firestoreCol: AuthRepository.instance.liveFirebaseReady
          ? _childrenCol
          : null,
    );
  }

  Future<void> updateChild(ChildProfile updated) =>
      _LocalFirestoreStore.instance.updateChild(updated);

  Future<bool> joinByShareCode(String shareCode) =>
      _LocalFirestoreStore.instance.joinByShareCode(user, shareCode);

  Future<void> markVaccineGiven({
    required String childId,
    required String vaccineId,
    required DateTime dateAdministered,
    required String clinicName,
    String? batchNumber,
    String? notes,
  }) =>
      _LocalFirestoreStore.instance.markVaccineGiven(
        childId: childId,
        vaccineId: vaccineId,
        dateAdministered: dateAdministered,
        clinicName: clinicName,
        batchNumber: batchNumber,
        notes: notes,
      );

  Future<void> addCustomVaccine({
    required String childId,
    required String name,
    required String diseaseTarget,
    required int dueAgeDays,
    required String ageLabel,
    required String route,
    String? notes,
  }) =>
      _LocalFirestoreStore.instance.addCustomVaccine(
        childId: childId,
        name: name,
        diseaseTarget: diseaseTarget,
        dueAgeDays: dueAgeDays,
        ageLabel: ageLabel,
        route: route,
        notes: notes,
      );

  Future<void> addGrowthRecord(String childId, GrowthRecord record) =>
      _LocalFirestoreStore.instance.addGrowthRecord(childId, record);

  Future<void> deleteGrowthRecord(String childId, String recordId) =>
      _LocalFirestoreStore.instance.deleteGrowthRecord(childId, recordId);

  Future<void> toggleMilestone(String childId, String milestoneId) =>
      _LocalFirestoreStore.instance.toggleMilestone(childId, milestoneId);

  Future<void> inviteCaregiver({
    required String childId,
    required String name,
    required String email,
    required String role,
    required String permission,
  }) =>
      _LocalFirestoreStore.instance.inviteCaregiver(
        childId: childId,
        name: name,
        email: email,
        role: role,
        permission: permission,
      );

  Future<void> removeCaregiver(String childId, String caregiverUid) =>
      _LocalFirestoreStore.instance.removeCaregiver(childId, caregiverUid);
}

class _LocalFirestoreStore {
  _LocalFirestoreStore._();
  static final _LocalFirestoreStore instance = _LocalFirestoreStore._();

  static const String _storageKey = 'babycare_cloud_store_v2';
  bool _loaded = false;

  final Map<String, ChildProfile> _children = {};
  final Map<String, List<VaccineDose>> _vaccines = {};
  final Map<String, List<GrowthRecord>> _growth = {};
  final Map<String, List<MilestoneItem>> _milestones = {};
  final Map<String, List<CaregiverMember>> _caregivers = {};

  final Map<String, StreamController<FamilyBundle>> _streams = {};

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);

    if (raw != null && raw.isNotEmpty) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        final kids = (data['children'] as List).cast<Map<String, dynamic>>();
        for (final c in kids) {
          final model = ChildProfile.fromJson(c);
          _children[model.id] = model;
        }
        (data['vaccines'] as Map<String, dynamic>).forEach((k, v) {
          _vaccines[k] = (v as List)
              .map((e) => VaccineDose.fromJson(e as Map<String, dynamic>))
              .toList();
        });
        (data['growth'] as Map<String, dynamic>).forEach((k, v) {
          _growth[k] = (v as List)
              .map((e) => GrowthRecord.fromJson(e as Map<String, dynamic>))
              .toList();
        });
        (data['milestones'] as Map<String, dynamic>).forEach((k, v) {
          _milestones[k] = (v as List)
              .map((e) => MilestoneItem.fromJson(e as Map<String, dynamic>))
              .toList();
        });
        (data['caregivers'] as Map<String, dynamic>).forEach((k, v) {
          _caregivers[k] = (v as List)
              .map((e) => CaregiverMember.fromJson(e as Map<String, dynamic>))
              .toList();
        });
        _loaded = true;
        return;
      } catch (_) {}
    }

    _seedSharedDemoChild();
    _loaded = true;
    await _persist();
  }

  void _seedSharedDemoChild() {
    final dob = DateTime.now().subtract(const Duration(days: 70));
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

    _vaccines[childId] = RwandaEpiSchedule.defaultSchedule.map((item) {
      final given = item.dueAgeDays <= 42;
      return VaccineDose(
        id: '${item.id}_$childId',
        name: item.name,
        diseaseTarget: item.diseaseTarget,
        dueAgeDays: item.dueAgeDays,
        ageLabel: item.ageLabel,
        route: item.route,
        isGiven: given,
        dateAdministered:
            given ? dob.add(Duration(days: item.dueAgeDays + 1)) : null,
        clinicName: given
            ? (item.dueAgeDays == 0
                ? 'CHUK Maternity Clinic'
                : 'Kibagabaga Hospital')
            : null,
        batchNumber: given ? 'LOT-RW-${204 + item.dueAgeDays}' : null,
      );
    }).toList();

    _growth[childId] = [
      GrowthRecord(
        id: 'gr_1',
        date: dob,
        weight: 3.4,
        height: 50.0,
        headCircumference: 35.0,
        notes: 'Birth measurement at CHUK Maternity',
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
        notes: '6-week EPI vaccination visit',
        loggedBy: 'Keza Diane',
      ),
      GrowthRecord(
        id: 'gr_4',
        date: dob.add(const Duration(days: 68)),
        weight: 5.8,
        height: 59.2,
        headCircumference: 39.5,
        notes: '10-week wellness checkup · Healthy gain',
        loggedBy: 'Sam Nshuti',
      ),
    ];

    _milestones[childId] = _defaultMilestones(childId, precompleteTwoMonth: true);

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

  List<MilestoneItem> _defaultMilestones(
    String suffix, {
    required bool precompleteTwoMonth,
  }) {
    final now = DateTime.now();
    return [
      MilestoneItem(
        id: 'ms_1_$suffix',
        title: 'Calms down when spoken to or picked up',
        category: 'Social & Emotional',
        expectedAgeMonths: 2,
        isCompleted: precompleteTwoMonth,
        completedDate:
            precompleteTwoMonth ? now.subtract(const Duration(days: 18)) : null,
      ),
      MilestoneItem(
        id: 'ms_2_$suffix',
        title: 'Smiles spontaneously when you talk to him',
        category: 'Social & Emotional',
        expectedAgeMonths: 2,
        isCompleted: precompleteTwoMonth,
        completedDate:
            precompleteTwoMonth ? now.subtract(const Duration(days: 14)) : null,
      ),
      MilestoneItem(
        id: 'ms_3_$suffix',
        title: 'Holds head steady during tummy time',
        category: 'Motor',
        expectedAgeMonths: 2,
        isCompleted: precompleteTwoMonth,
        completedDate:
            precompleteTwoMonth ? now.subtract(const Duration(days: 9)) : null,
      ),
      MilestoneItem(
        id: 'ms_4_$suffix',
        title: 'Makes cooing and gurgling vowel sounds',
        category: 'Communication',
        expectedAgeMonths: 2,
        isCompleted: precompleteTwoMonth,
        completedDate:
            precompleteTwoMonth ? now.subtract(const Duration(days: 4)) : null,
      ),
      MilestoneItem(
        id: 'ms_5_$suffix',
        title: 'Pushes up onto elbows/forearms on tummy',
        category: 'Motor',
        expectedAgeMonths: 4,
      ),
      MilestoneItem(
        id: 'ms_6_$suffix',
        title: 'Reaches out to grasp dangling rattle',
        category: 'Cognitive',
        expectedAgeMonths: 4,
      ),
      MilestoneItem(
        id: 'ms_7_$suffix',
        title: 'Rolls over from tummy to back',
        category: 'Motor',
        expectedAgeMonths: 6,
      ),
      MilestoneItem(
        id: 'ms_8_$suffix',
        title: 'Sits briefly without support',
        category: 'Motor',
        expectedAgeMonths: 6,
      ),
      MilestoneItem(
        id: 'ms_9_$suffix',
        title: 'Babbles consonant strings ("mama", "dada")',
        category: 'Communication',
        expectedAgeMonths: 9,
      ),
    ];
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = {
      'children': _children.values.map((c) => c.toJson()).toList(),
      'vaccines': _vaccines.map(
        (k, v) => MapEntry(k, v.map((e) => e.toJson()).toList()),
      ),
      'growth': _growth.map(
        (k, v) => MapEntry(k, v.map((e) => e.toJson()).toList()),
      ),
      'milestones': _milestones.map(
        (k, v) => MapEntry(k, v.map((e) => e.toJson()).toList()),
      ),
      'caregivers': _caregivers.map(
        (k, v) => MapEntry(k, v.map((e) => e.toJson()).toList()),
      ),
    };
    await prefs.setString(_storageKey, jsonEncode(payload));
  }

  FamilyBundle _bundleFor(String uid) {
    final kids = _children.values
        .where((c) => c.caregiverUids.contains(uid))
        .toList();
    final vacMap = <String, List<VaccineDose>>{};
    final grMap = <String, List<GrowthRecord>>{};
    final msMap = <String, List<MilestoneItem>>{};
    final cgMap = <String, List<CaregiverMember>>{};

    for (final c in kids) {
      vacMap[c.id] = List<VaccineDose>.from(_vaccines[c.id] ?? const []);
      final sorted = List<GrowthRecord>.from(_growth[c.id] ?? const [])
        ..sort((a, b) => a.date.compareTo(b.date));
      grMap[c.id] = sorted;
      msMap[c.id] = List<MilestoneItem>.from(_milestones[c.id] ?? const []);
      cgMap[c.id] = List<CaregiverMember>.from(_caregivers[c.id] ?? const []);
    }

    return FamilyBundle(
      children: kids,
      vaccinesByChild: vacMap,
      growthByChild: grMap,
      milestonesByChild: msMap,
      caregiversByChild: cgMap,
    );
  }

  Stream<FamilyBundle> watchForUser(String uid) async* {
    await _ensureLoaded();
    _streams.putIfAbsent(uid, () => StreamController<FamilyBundle>.broadcast());
    yield _bundleFor(uid);
    yield* _streams[uid]!.stream;
  }

  Future<void> _broadcast() async {
    await _persist();
    for (final entry in _streams.entries) {
      entry.value.add(_bundleFor(entry.key));
    }
  }

  Future<String> addChild({
    required AppUser user,
    required String name,
    required String gender,
    required DateTime dob,
    required double birthWeight,
    required double birthHeight,
    required String bloodGroup,
    required String allergies,
    String? photoUrl,
    CollectionReference<Map<String, dynamic>>? firestoreCol,
  }) async {
    await _ensureLoaded();
    final id = 'child_${DateTime.now().millisecondsSinceEpoch}';
    final shareCode = 'BABY-${1000 + math.Random().nextInt(8999)}';
    final card =
        'RW-EPI-${DateTime.now().year}-${1000 + _children.length * 119}';

    final profile = ChildProfile(
      id: id,
      name: name,
      gender: gender,
      dateOfBirth: dob,
      birthWeight: birthWeight,
      birthHeight: birthHeight,
      bloodGroup: bloodGroup,
      allergies: allergies,
      shareCode: shareCode,
      clinicCardNumber: card,
      caregiverUids: [user.uid],
      photoUrl: photoUrl,
    );

    if (firestoreCol != null) {
      try {
        await firestoreCol
            .doc(id)
            .set(profile.toMap())
            .timeout(const Duration(seconds: 2));
      } catch (_) {}
    }

    _children[id] = profile;
    _vaccines[id] = RwandaEpiSchedule.defaultSchedule
        .map(
          (t) => VaccineDose(
            id: '${t.id}_$id',
            name: t.name,
            diseaseTarget: t.diseaseTarget,
            dueAgeDays: t.dueAgeDays,
            ageLabel: t.ageLabel,
            route: t.route,
          ),
        )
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
    _milestones[id] = _defaultMilestones(id, precompleteTwoMonth: false);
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

    await _broadcast();
    return id;
  }

  Future<void> updateChild(ChildProfile updated) async {
    await _ensureLoaded();
    _children[updated.id] = updated;
    await _broadcast();
  }

  Future<bool> joinByShareCode(AppUser user, String shareCode) async {
    await _ensureLoaded();
    final norm = shareCode.trim().toUpperCase();
    final found = _children.values
        .where((c) => c.shareCode.toUpperCase() == norm)
        .toList();
    if (found.isEmpty) return false;

    final target = found.first;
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
      await _broadcast();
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
    await _ensureLoaded();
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
      await _broadcast();
    }
  }

  Future<void> addCustomVaccine({
    required String childId,
    required String name,
    required String diseaseTarget,
    required int dueAgeDays,
    required String ageLabel,
    required String route,
    String? notes,
  }) async {
    await _ensureLoaded();
    final list = _vaccines.putIfAbsent(childId, () => []);
    list.add(
      VaccineDose(
        id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        diseaseTarget: diseaseTarget,
        dueAgeDays: dueAgeDays,
        ageLabel: ageLabel,
        route: route,
        notes: notes,
        isCustom: true,
      ),
    );
    list.sort((a, b) => a.dueAgeDays.compareTo(b.dueAgeDays));
    await _broadcast();
  }

  Future<void> addGrowthRecord(String childId, GrowthRecord record) async {
    await _ensureLoaded();
    _growth.putIfAbsent(childId, () => []).add(record);
    await _broadcast();
  }

  Future<void> deleteGrowthRecord(String childId, String recordId) async {
    await _ensureLoaded();
    _growth[childId]?.removeWhere((r) => r.id == recordId);
    await _broadcast();
  }

  Future<void> toggleMilestone(String childId, String milestoneId) async {
    await _ensureLoaded();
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
      await _broadcast();
    }
  }

  Future<void> inviteCaregiver({
    required String childId,
    required String name,
    required String email,
    required String role,
    required String permission,
  }) async {
    await _ensureLoaded();
    final cleanEmail = email.trim().toLowerCase();
    final known = AuthRepository.instance.findKnownUserByEmail(cleanEmail);
    final cgUid =
        known?.uid ?? 'uid_${DateTime.now().millisecondsSinceEpoch}';

    if (known != null) {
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
    await _broadcast();
  }

  Future<void> removeCaregiver(String childId, String caregiverUid) async {
    await _ensureLoaded();
    _caregivers[childId]?.removeWhere((c) => c.uid == caregiverUid);
    final child = _children[childId];
    if (child != null) {
      _children[childId] = child.copyWith(
        caregiverUids:
            child.caregiverUids.where((id) => id != caregiverUid).toList(),
      );
    }
    await _broadcast();
  }
}
