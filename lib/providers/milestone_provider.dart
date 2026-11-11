import 'package:flutter/material.dart';
import '../models/milestone_model.dart';
import '../services/storage_service.dart';

class MilestoneProvider extends ChangeNotifier {
  List<MilestoneModel> _milestones = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<MilestoneModel> get milestones => _milestones;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get completedCount => _milestones.where((m) => m.isCompleted).length;
  int get totalCount => _milestones.length;

  Future<void> loadMilestones(String childId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _milestones = await StorageService.getMilestones(childId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load milestones: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleMilestone(String milestoneId, String childId) async {
    final index = _milestones.indexWhere((m) => m.id == milestoneId);
    if (index != -1) {
      final current = _milestones[index];
      final newCompleted = !current.isCompleted;
      _milestones[index] = current.copyWith(
        isCompleted: newCompleted,
        completedDate: newCompleted ? DateTime.now() : null,
      );
      await StorageService.saveMilestones(childId, _milestones);
      notifyListeners();
    }
  }
}
