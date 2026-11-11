import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/measurement_model.dart';
import '../services/storage_service.dart';

class GrowthProvider extends ChangeNotifier {
  final _uuid = const Uuid();
  List<MeasurementModel> _measurements = [];
  String _activeMetric = 'Weight'; // 'Weight', 'Height', 'Head'
  bool _isLoading = false;
  String? _errorMessage;

  List<MeasurementModel> get measurements => _measurements;
  String get activeMetric => _activeMetric;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setActiveMetric(String metric) {
    _activeMetric = metric;
    notifyListeners();
  }

  Future<void> loadMeasurements(String childId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _measurements = await StorageService.getMeasurements(childId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load growth measurements: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  MeasurementModel? get latestMeasurement =>
      _measurements.isNotEmpty ? _measurements.last : null;

  MeasurementModel? get previousMeasurement =>
      _measurements.length > 1 ? _measurements[_measurements.length - 2] : null;

  double get weightDelta {
    if (_measurements.length < 2) return 0.0;
    return latestMeasurement!.weight - previousMeasurement!.weight;
  }

  double get heightDelta {
    if (_measurements.length < 2) return 0.0;
    return latestMeasurement!.height - previousMeasurement!.height;
  }

  Future<void> addMeasurement({
    required String childId,
    required DateTime date,
    required double weight,
    required double height,
    double? headCircumference,
    String? notes,
  }) async {
    final newEntry = MeasurementModel(
      id: _uuid.v4(),
      childId: childId,
      date: date,
      weight: weight,
      height: height,
      headCircumference: headCircumference,
      notes: notes,
    );

    _measurements.add(newEntry);
    _measurements.sort((a, b) => a.date.compareTo(b.date));
    await StorageService.saveMeasurements(childId, _measurements);
    notifyListeners();
  }

  Future<void> deleteMeasurement(String measurementId, String childId) async {
    _measurements.removeWhere((m) => m.id == measurementId);
    await StorageService.saveMeasurements(childId, _measurements);
    notifyListeners();
  }
}
