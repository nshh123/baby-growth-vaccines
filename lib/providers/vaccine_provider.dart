import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/vaccine_model.dart';
import '../services/storage_service.dart';

class VaccineProvider extends ChangeNotifier {
  final _uuid = const Uuid();
  List<VaccineModel> _vaccines = [];
  String _selectedFilter = 'All'; // 'All', 'Done', 'Due', 'Late'
  bool _isLoading = false;
  String? _errorMessage;

  List<VaccineModel> get vaccines => _vaccines;
  String get selectedFilter => _selectedFilter;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  Future<void> loadVaccines(String childId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _vaccines = await StorageService.getVaccines(childId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load vaccine schedule: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  List<VaccineModel> getFilteredVaccines(DateTime childDob) {
    if (_selectedFilter == 'All') return _vaccines;
    return _vaccines.where((v) {
      final status = v.computeStatus(childDob);
      if (_selectedFilter == 'Done') return status == VaccineStatus.done;
      if (_selectedFilter == 'Due') return status == VaccineStatus.dueSoon;
      if (_selectedFilter == 'Late') return status == VaccineStatus.late;
      return true;
    }).toList();
  }

  int getDoneCount(DateTime childDob) =>
      _vaccines.where((v) => v.computeStatus(childDob) == VaccineStatus.done).length;

  int getDueCount(DateTime childDob) =>
      _vaccines.where((v) => v.computeStatus(childDob) == VaccineStatus.dueSoon).length;

  int getLateCount(DateTime childDob) =>
      _vaccines.where((v) => v.computeStatus(childDob) == VaccineStatus.late).length;

  // Next upcoming vaccine dose
  VaccineModel? getNextUpcomingVaccine(DateTime childDob) {
    final pending = _vaccines.where((v) => !v.isGiven).toList();
    if (pending.isEmpty) return null;
    pending.sort((a, b) => a.dueAgeDays.compareTo(b.dueAgeDays));
    return pending.first;
  }

  // Mark vaccine as given
  Future<void> markVaccineGiven({
    required String vaccineId,
    required String childId,
    required DateTime dateAdministered,
    required String clinicName,
    String? batchNumber,
    String? notes,
  }) async {
    final index = _vaccines.indexWhere((v) => v.id == vaccineId);
    if (index != -1) {
      _vaccines[index] = _vaccines[index].copyWith(
        isGiven: true,
        dateAdministered: dateAdministered,
        clinicName: clinicName,
        batchNumber: batchNumber,
        notes: notes,
      );
      await StorageService.saveVaccines(childId, _vaccines);
      notifyListeners();
    }
  }

  // Add custom vaccine
  Future<void> addCustomVaccine({
    required String childId,
    required String name,
    required String diseaseTarget,
    required int dueAgeDays,
    required String ageLabel,
    required String route,
    String? notes,
  }) async {
    final customVaccine = VaccineModel(
      id: 'custom_${_uuid.v4().substring(0, 8)}',
      childId: childId,
      name: name,
      diseaseTarget: diseaseTarget,
      dueAgeDays: dueAgeDays,
      ageLabel: ageLabel,
      route: route,
      notes: notes,
      isCustom: true,
    );

    _vaccines.add(customVaccine);
    _vaccines.sort((a, b) => a.dueAgeDays.compareTo(b.dueAgeDays));
    await StorageService.saveVaccines(childId, _vaccines);
    notifyListeners();
  }
}
