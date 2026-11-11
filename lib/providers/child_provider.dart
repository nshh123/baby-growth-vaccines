import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/child_model.dart';
import '../models/measurement_model.dart';
import '../services/storage_service.dart';
import '../services/mock_data_seed.dart';

class ChildProvider extends ChangeNotifier {
  final _uuid = const Uuid();
  List<ChildModel> _children = [];
  ChildModel? _activeChild;
  bool _isLoading = false;
  String? _errorMessage;

  List<ChildModel> get children => _children;
  ChildModel? get activeChild => _activeChild;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> init() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await StorageService.ensureInitialized();
      _children = await StorageService.getChildren();

      final activeId = await StorageService.getActiveChildId();
      if (_children.isNotEmpty) {
        if (activeId != null) {
          _activeChild = _children.firstWhere(
            (c) => c.id == activeId,
            orElse: () => _children.first,
          );
        } else {
          _activeChild = _children.first;
        }
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load child profile: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectChild(String childId) async {
    final found = _children.where((c) => c.id == childId);
    if (found.isNotEmpty) {
      _activeChild = found.first;
      await StorageService.setActiveChildId(childId);
      notifyListeners();
    }
  }

  Future<ChildModel> addChild({
    required String name,
    required String gender,
    required DateTime dateOfBirth,
    required double birthWeight,
    required double birthHeight,
    String bloodGroup = 'O+',
    String allergies = 'None known',
  }) async {
    _isLoading = true;
    notifyListeners();

    final childId = 'child_${_uuid.v4().substring(0, 8)}';
    final shareCode = 'BABY-${(1000 + _children.length * 137).toString()}';
    final newChild = ChildModel(
      id: childId,
      name: name,
      gender: gender,
      dateOfBirth: dateOfBirth,
      birthWeight: birthWeight,
      birthHeight: birthHeight,
      bloodGroup: bloodGroup,
      allergies: allergies,
      shareCode: shareCode,
      avatarColorIndex: _children.length % 5,
    );

    _children.add(newChild);
    _activeChild = newChild;

    // Seed default schedule & measurements for this child
    final vaccines = MockDataSeed.generateVaccinesForChild(childId, dateOfBirth);
    final measurements = [
      MeasurementModel(
        id: _uuid.v4(),
        childId: childId,
        date: dateOfBirth,
        weight: birthWeight,
        height: birthHeight,
        notes: 'Birth measurement',
      ),
    ];
    final milestones = MockDataSeed.generateMilestones(childId);
    final caregivers = MockDataSeed.generateCaregivers(childId);

    await StorageService.saveChildren(_children);
    await StorageService.setActiveChildId(childId);
    await StorageService.saveVaccines(childId, vaccines);
    await StorageService.saveMeasurements(childId, measurements);
    await StorageService.saveMilestones(childId, milestones);
    await StorageService.saveCaregivers(childId, caregivers);

    _isLoading = false;
    notifyListeners();
    return newChild;
  }

  Future<void> updateChild(ChildModel updated) async {
    final index = _children.indexWhere((c) => c.id == updated.id);
    if (index != -1) {
      _children[index] = updated;
      if (_activeChild?.id == updated.id) {
        _activeChild = updated;
      }
      await StorageService.saveChildren(_children);
      notifyListeners();
    }
  }
}
