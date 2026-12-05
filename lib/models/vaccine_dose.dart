import 'package:cloud_firestore/cloud_firestore.dart';

enum VaccineStatus { done, dueSoon, late, pending }

class VaccineDose {
  const VaccineDose({
    required this.id,
    required this.name,
    required this.diseaseTarget,
    required this.dueAgeDays,
    required this.ageLabel,
    this.route = 'Intramuscular',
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

  Map<String, dynamic> toMap() => {
        'name': name,
        'diseaseTarget': diseaseTarget,
        'dueAgeDays': dueAgeDays,
        'ageLabel': ageLabel,
        'route': route,
        'isGiven': isGiven,
        'dateAdministered': dateAdministered != null
            ? Timestamp.fromDate(dateAdministered!)
            : null,
        'clinicName': clinicName,
        'batchNumber': batchNumber,
        'notes': notes,
        'isCustom': isCustom,
      };

  factory VaccineDose.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawAdmin = data['dateAdministered'];
    return VaccineDose(
      id: doc.id,
      name: (data['name'] ?? '') as String,
      diseaseTarget: (data['diseaseTarget'] ?? '') as String,
      dueAgeDays: (data['dueAgeDays'] as num?)?.toInt() ?? 0,
      ageLabel: (data['ageLabel'] ?? 'At Birth') as String,
      route: (data['route'] ?? 'Intramuscular') as String,
      isGiven: (data['isGiven'] ?? false) as bool,
      dateAdministered: rawAdmin is Timestamp
          ? rawAdmin.toDate()
          : (rawAdmin is String ? DateTime.tryParse(rawAdmin) : null),
      clinicName: data['clinicName'] as String?,
      batchNumber: data['batchNumber'] as String?,
      notes: data['notes'] as String?,
      isCustom: (data['isCustom'] ?? false) as bool,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'diseaseTarget': diseaseTarget,
        'dueAgeDays': dueAgeDays,
        'ageLabel': ageLabel,
        'route': route,
        'isGiven': isGiven,
        'dateAdministered': dateAdministered?.toIso8601String(),
        'clinicName': clinicName,
        'batchNumber': batchNumber,
        'notes': notes,
        'isCustom': isCustom,
      };

  factory VaccineDose.fromJson(Map<String, dynamic> json) => VaccineDose(
        id: json['id'] as String,
        name: json['name'] as String,
        diseaseTarget: (json['diseaseTarget'] ?? '') as String,
        dueAgeDays: (json['dueAgeDays'] as num?)?.toInt() ?? 0,
        ageLabel: (json['ageLabel'] ?? '') as String,
        route: (json['route'] ?? 'Intramuscular') as String,
        isGiven: (json['isGiven'] ?? false) as bool,
        dateAdministered: json['dateAdministered'] != null
            ? DateTime.tryParse(json['dateAdministered'] as String)
            : null,
        clinicName: json['clinicName'] as String?,
        batchNumber: json['batchNumber'] as String?,
        notes: json['notes'] as String?,
        isCustom: (json['isCustom'] ?? false) as bool,
      );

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
