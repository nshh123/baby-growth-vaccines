import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/caregiver_model.dart';
import '../services/storage_service.dart';

class CaregiverProvider extends ChangeNotifier {
  final _uuid = const Uuid();
  List<CaregiverModel> _caregivers = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CaregiverModel> get caregivers => _caregivers;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadCaregivers(String childId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _caregivers = await StorageService.getCaregivers(childId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load caregivers: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> inviteCaregiver({
    required String childId,
    required String name,
    required String email,
    required String role,
    String permission = 'Editor',
  }) async {
    final newCaregiver = CaregiverModel(
      id: _uuid.v4(),
      childId: childId,
      name: name,
      email: email,
      role: role,
      permission: permission,
      isCurrentUser: false,
      joinedAt: DateTime.now(),
    );

    _caregivers.add(newCaregiver);
    await StorageService.saveCaregivers(childId, _caregivers);
    notifyListeners();
  }

  Future<void> removeCaregiver(String caregiverId, String childId) async {
    _caregivers.removeWhere((c) => c.id == caregiverId && !c.isCurrentUser);
    await StorageService.saveCaregivers(childId, _caregivers);
    notifyListeners();
  }
}
