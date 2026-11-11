import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/child_model.dart';
import '../models/vaccine_model.dart';
import '../models/measurement_model.dart';
import '../models/milestone_model.dart';
import '../models/caregiver_model.dart';
import 'mock_data_seed.dart';

class StorageService {
  static const String _keyChildren = 'app_children_list';
  static const String _keyActiveChildId = 'app_active_child_id';
  static const String _keyVaccinesPrefix = 'app_vaccines_';
  static const String _keyMeasurementsPrefix = 'app_measurements_';
  static const String _keyMilestonesPrefix = 'app_milestones_';
  static const String _keyCaregiversPrefix = 'app_caregivers_';

  static Future<SharedPreferences> get _prefs async =>
      await SharedPreferences.getInstance();

  // Initialize and seed if fresh install
  static Future<void> ensureInitialized() async {
    final prefs = await _prefs;
    if (!prefs.containsKey(_keyChildren)) {
      final defaultChild = MockDataSeed.defaultChild;
      await saveChildren([defaultChild]);
      await setActiveChildId(defaultChild.id);

      final vaccines = MockDataSeed.generateVaccinesForChild(
        defaultChild.id,
        defaultChild.dateOfBirth,
      );
      await saveVaccines(defaultChild.id, vaccines);

      final measurements = MockDataSeed.generateMeasurements(
        defaultChild.id,
        defaultChild.dateOfBirth,
      );
      await saveMeasurements(defaultChild.id, measurements);

      final milestones = MockDataSeed.generateMilestones(defaultChild.id);
      await saveMilestones(defaultChild.id, milestones);

      final caregivers = MockDataSeed.generateCaregivers(defaultChild.id);
      await saveCaregivers(defaultChild.id, caregivers);
    }
  }

  // Children
  static Future<List<ChildModel>> getChildren() async {
    final prefs = await _prefs;
    final jsonStr = prefs.getString(_keyChildren);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final List decoded = jsonDecode(jsonStr);
      return decoded.map((e) => ChildModel.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveChildren(List<ChildModel> children) async {
    final prefs = await _prefs;
    final jsonStr = jsonEncode(children.map((c) => c.toJson()).toList());
    await prefs.setString(_keyChildren, jsonStr);
  }

  static Future<String?> getActiveChildId() async {
    final prefs = await _prefs;
    return prefs.getString(_keyActiveChildId);
  }

  static Future<void> setActiveChildId(String childId) async {
    final prefs = await _prefs;
    await prefs.setString(_keyActiveChildId, childId);
  }

  // Vaccines
  static Future<List<VaccineModel>> getVaccines(String childId) async {
    final prefs = await _prefs;
    final jsonStr = prefs.getString('$_keyVaccinesPrefix$childId');
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final List decoded = jsonDecode(jsonStr);
      return decoded.map((e) => VaccineModel.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveVaccines(String childId, List<VaccineModel> vaccines) async {
    final prefs = await _prefs;
    final jsonStr = jsonEncode(vaccines.map((v) => v.toJson()).toList());
    await prefs.setString('$_keyVaccinesPrefix$childId', jsonStr);
  }

  // Measurements
  static Future<List<MeasurementModel>> getMeasurements(String childId) async {
    final prefs = await _prefs;
    final jsonStr = prefs.getString('$_keyMeasurementsPrefix$childId');
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final List decoded = jsonDecode(jsonStr);
      final list = decoded.map((e) => MeasurementModel.fromJson(e)).toList();
      list.sort((a, b) => a.date.compareTo(b.date));
      return list;
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveMeasurements(
      String childId, List<MeasurementModel> measurements) async {
    final prefs = await _prefs;
    final jsonStr = jsonEncode(measurements.map((m) => m.toJson()).toList());
    await prefs.setString('$_keyMeasurementsPrefix$childId', jsonStr);
  }

  // Milestones
  static Future<List<MilestoneModel>> getMilestones(String childId) async {
    final prefs = await _prefs;
    final jsonStr = prefs.getString('$_keyMilestonesPrefix$childId');
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final List decoded = jsonDecode(jsonStr);
      return decoded.map((e) => MilestoneModel.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveMilestones(
      String childId, List<MilestoneModel> milestones) async {
    final prefs = await _prefs;
    final jsonStr = jsonEncode(milestones.map((m) => m.toJson()).toList());
    await prefs.setString('$_keyMilestonesPrefix$childId', jsonStr);
  }

  // Caregivers
  static Future<List<CaregiverModel>> getCaregivers(String childId) async {
    final prefs = await _prefs;
    final jsonStr = prefs.getString('$_keyCaregiversPrefix$childId');
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final List decoded = jsonDecode(jsonStr);
      return decoded.map((e) => CaregiverModel.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveCaregivers(
      String childId, List<CaregiverModel> caregivers) async {
    final prefs = await _prefs;
    final jsonStr = jsonEncode(caregivers.map((c) => c.toJson()).toList());
    await prefs.setString('$_keyCaregiversPrefix$childId', jsonStr);
  }
}
