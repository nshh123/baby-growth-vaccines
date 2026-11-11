import 'package:uuid/uuid.dart';
import '../models/child_model.dart';
import '../models/vaccine_model.dart';
import '../models/measurement_model.dart';
import '../models/milestone_model.dart';
import '../models/caregiver_model.dart';
import '../core/constants/rwanda_epi_schedule.dart';

class MockDataSeed {
  static const _uuid = Uuid();

  static ChildModel get defaultChild {
    // 10 weeks old child (born 70 days ago)
    final dob = DateTime.now().subtract(const Duration(days: 70));
    return ChildModel(
      id: 'child_liam_001',
      name: 'Liam Mugisha',
      gender: 'Male',
      dateOfBirth: dob,
      birthWeight: 3.4,
      birthHeight: 50.0,
      bloodGroup: 'O+',
      allergies: 'None known',
      shareCode: 'BABY-9824',
      clinicCardNumber: 'RW-EPI-2026-0812',
      avatarColorIndex: 0,
    );
  }

  static List<VaccineModel> generateVaccinesForChild(String childId, DateTime childDob) {
    return RwandaEpiSchedule.defaultSchedule.map((item) {
      final isPastAtBirth = item.dueAgeDays == 0;
      final isPast6Weeks = item.dueAgeDays == 42;

      // Seed At Birth and 6 Weeks as already given
      final isGiven = isPastAtBirth || isPast6Weeks;
      DateTime? administeredDate;
      String? clinic;

      if (isPastAtBirth) {
        administeredDate = childDob.add(const Duration(days: 1));
        clinic = 'CHUK Maternity Clinic';
      } else if (isPast6Weeks) {
        administeredDate = childDob.add(const Duration(days: 43));
        clinic = 'Kibagabaga Health Center';
      }

      return VaccineModel(
        id: '${item.id}_$childId',
        childId: childId,
        name: item.name,
        diseaseTarget: item.diseaseTarget,
        dueAgeDays: item.dueAgeDays,
        ageLabel: item.ageLabel,
        route: item.route,
        description: item.description,
        isGiven: isGiven,
        dateAdministered: administeredDate,
        clinicName: clinic,
        batchNumber: isGiven ? 'LOT-RW-${item.dueAgeDays + 104}' : null,
      );
    }).toList();
  }

  static List<MeasurementModel> generateMeasurements(String childId, DateTime childDob) {
    return [
      MeasurementModel(
        id: _uuid.v4(),
        childId: childId,
        date: childDob,
        weight: 3.4,
        height: 50.0,
        headCircumference: 35.0,
        notes: 'Birth measurement at hospital',
      ),
      MeasurementModel(
        id: _uuid.v4(),
        childId: childId,
        date: childDob.add(const Duration(days: 14)),
        weight: 3.9,
        height: 52.0,
        headCircumference: 36.2,
        notes: '2-week neonatal checkup',
      ),
      MeasurementModel(
        id: _uuid.v4(),
        childId: childId,
        date: childDob.add(const Duration(days: 42)),
        weight: 4.9,
        height: 56.5,
        headCircumference: 38.0,
        notes: '6-week EPI vaccination clinic',
      ),
      MeasurementModel(
        id: _uuid.v4(),
        childId: childId,
        date: childDob.add(const Duration(days: 68)),
        weight: 5.8,
        height: 59.2,
        headCircumference: 39.5,
        notes: '10-week wellness checkup - Healthy weight gain',
      ),
    ];
  }

  static List<MilestoneModel> generateMilestones(String childId) {
    final now = DateTime.now();
    return [
      MilestoneModel(
        id: _uuid.v4(),
        childId: childId,
        title: 'Calms down when spoken to or picked up',
        category: 'Social & Emotional',
        expectedAgeMonths: 2,
        isCompleted: true,
        completedDate: now.subtract(const Duration(days: 20)),
        notes: 'Smiles softly when mom or dad talks',
      ),
      MilestoneModel(
        id: _uuid.v4(),
        childId: childId,
        title: 'First spontaneous social smile',
        category: 'Social & Emotional',
        expectedAgeMonths: 2,
        isCompleted: true,
        completedDate: now.subtract(const Duration(days: 15)),
        notes: 'Big bright smile looking at mommy',
      ),
      MilestoneModel(
        id: _uuid.v4(),
        childId: childId,
        title: 'Holds head up when on tummy',
        category: 'Motor',
        expectedAgeMonths: 2,
        isCompleted: true,
        completedDate: now.subtract(const Duration(days: 10)),
        notes: 'Lifted head 45 degrees during tummy time',
      ),
      MilestoneModel(
        id: _uuid.v4(),
        childId: childId,
        title: 'Makes sounds other than crying (cooing, gurgling)',
        category: 'Communication',
        expectedAgeMonths: 2,
        isCompleted: true,
        completedDate: now.subtract(const Duration(days: 5)),
        notes: 'Cooing and responding to vocal play',
      ),
      MilestoneModel(
        id: _uuid.v4(),
        childId: childId,
        title: 'Pushes up on elbows during tummy time',
        category: 'Motor',
        expectedAgeMonths: 4,
        isCompleted: false,
      ),
      MilestoneModel(
        id: _uuid.v4(),
        childId: childId,
        title: 'Reaches out for dangling toys',
        category: 'Cognitive',
        expectedAgeMonths: 4,
        isCompleted: false,
      ),
      MilestoneModel(
        id: _uuid.v4(),
        childId: childId,
        title: 'Rolls from tummy to back',
        category: 'Motor',
        expectedAgeMonths: 6,
        isCompleted: false,
      ),
      MilestoneModel(
        id: _uuid.v4(),
        childId: childId,
        title: 'Sits without support',
        category: 'Motor',
        expectedAgeMonths: 6,
        isCompleted: false,
      ),
      MilestoneModel(
        id: _uuid.v4(),
        childId: childId,
        title: 'First words ("Mama", "Dada")',
        category: 'Communication',
        expectedAgeMonths: 9,
        isCompleted: false,
      ),
    ];
  }

  static List<CaregiverModel> generateCaregivers(String childId) {
    return [
      CaregiverModel(
        id: 'cg_01',
        childId: childId,
        name: 'Sam Nshuti',
        email: 'nshutisam61@gmail.com',
        role: 'Mother',
        permission: 'Owner',
        isCurrentUser: true,
        joinedAt: DateTime.now().subtract(const Duration(days: 70)),
      ),
      CaregiverModel(
        id: 'cg_02',
        childId: childId,
        name: 'Keza Diane',
        email: 'keza.diane@example.com',
        role: 'Father',
        permission: 'Editor',
        isCurrentUser: false,
        joinedAt: DateTime.now().subtract(const Duration(days: 60)),
      ),
    ];
  }
}
