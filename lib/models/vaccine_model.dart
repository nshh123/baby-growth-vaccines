enum VaccineStatus {
  done,
  dueSoon,
  late,
  pending,
}

class VaccineModel {
  final String id;
  final String childId;
  final String name;
  final String diseaseTarget;
  final int dueAgeDays;
  final String ageLabel;
  final String route;
  final String description;
  final bool isGiven;
  final DateTime? dateAdministered;
  final String? clinicName;
  final String? batchNumber;
  final String? notes;
  final bool isCustom;

  VaccineModel({
    required this.id,
    required this.childId,
    required this.name,
    required this.diseaseTarget,
    required this.dueAgeDays,
    required this.ageLabel,
    this.route = 'Intramuscular',
    this.description = '',
    this.isGiven = false,
    this.dateAdministered,
    this.clinicName,
    this.batchNumber,
    this.notes,
    this.isCustom = false,
  });

  DateTime calculateTargetDate(DateTime childDob) {
    return childDob.add(Duration(days: dueAgeDays));
  }

  VaccineStatus computeStatus(DateTime childDob) {
    if (isGiven) return VaccineStatus.done;

    final targetDate = calculateTargetDate(childDob);
    final now = DateTime.now();
    final differenceDays = targetDate.difference(now).inDays;

    if (differenceDays < -7) {
      // More than 1 week past due date
      return VaccineStatus.late;
    } else if (differenceDays <= 14) {
      // Due within next 14 days or due today / slightly overdue
      return VaccineStatus.dueSoon;
    } else {
      return VaccineStatus.pending;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'childId': childId,
      'name': name,
      'diseaseTarget': diseaseTarget,
      'dueAgeDays': dueAgeDays,
      'ageLabel': ageLabel,
      'route': route,
      'description': description,
      'isGiven': isGiven,
      'dateAdministered': dateAdministered?.toIso8601String(),
      'clinicName': clinicName,
      'batchNumber': batchNumber,
      'notes': notes,
      'isCustom': isCustom,
    };
  }

  factory VaccineModel.fromJson(Map<String, dynamic> json) {
    return VaccineModel(
      id: json['id'] as String,
      childId: json['childId'] as String,
      name: json['name'] as String,
      diseaseTarget: json['diseaseTarget'] as String? ?? '',
      dueAgeDays: json['dueAgeDays'] as int? ?? 0,
      ageLabel: json['ageLabel'] as String? ?? '',
      route: json['route'] as String? ?? 'Intramuscular',
      description: json['description'] as String? ?? '',
      isGiven: json['isGiven'] as bool? ?? false,
      dateAdministered: json['dateAdministered'] != null
          ? DateTime.parse(json['dateAdministered'] as String)
          : null,
      clinicName: json['clinicName'] as String?,
      batchNumber: json['batchNumber'] as String?,
      notes: json['notes'] as String?,
      isCustom: json['isCustom'] as bool? ?? false,
    );
  }

  VaccineModel copyWith({
    String? id,
    String? childId,
    String? name,
    String? diseaseTarget,
    int? dueAgeDays,
    String? ageLabel,
    String? route,
    String? description,
    bool? isGiven,
    DateTime? dateAdministered,
    String? clinicName,
    String? batchNumber,
    String? notes,
    bool? isCustom,
  }) {
    return VaccineModel(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      name: name ?? this.name,
      diseaseTarget: diseaseTarget ?? this.diseaseTarget,
      dueAgeDays: dueAgeDays ?? this.dueAgeDays,
      ageLabel: ageLabel ?? this.ageLabel,
      route: route ?? this.route,
      description: description ?? this.description,
      isGiven: isGiven ?? this.isGiven,
      dateAdministered: dateAdministered ?? this.dateAdministered,
      clinicName: clinicName ?? this.clinicName,
      batchNumber: batchNumber ?? this.batchNumber,
      notes: notes ?? this.notes,
      isCustom: isCustom ?? this.isCustom,
    );
  }
}
