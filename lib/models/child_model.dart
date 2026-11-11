class ChildModel {
  final String id;
  final String name;
  final String gender; // 'Male' or 'Female'
  final DateTime dateOfBirth;
  final double birthWeight; // in kg
  final double birthHeight; // in cm
  final String bloodGroup; // 'O+', 'A+', 'B+', etc.
  final String allergies;
  final String shareCode;
  final String clinicCardNumber;
  final int avatarColorIndex;

  ChildModel({
    required this.id,
    required this.name,
    required this.gender,
    required this.dateOfBirth,
    required this.birthWeight,
    required this.birthHeight,
    this.bloodGroup = 'O+',
    this.allergies = 'None known',
    required this.shareCode,
    this.clinicCardNumber = 'RW-EPI-2026-0941',
    this.avatarColorIndex = 0,
  });

  int get ageInDays {
    return DateTime.now().difference(dateOfBirth).inDays;
  }

  int get ageInWeeks {
    return (ageInDays / 7).floor();
  }

  int get ageInMonths {
    final now = DateTime.now();
    int months = (now.year - dateOfBirth.year) * 12 + now.month - dateOfBirth.month;
    if (now.day < dateOfBirth.day) {
      months--;
    }
    return months < 0 ? 0 : months;
  }

  String get formattedAge {
    final days = ageInDays;
    if (days < 0) return 'Newborn';
    if (days < 14) return '$days Days Old';
    if (days < 90) return '$ageInWeeks Weeks Old';
    if (ageInMonths < 24) return '$ageInMonths Months Old';
    final years = (ageInMonths / 12).floor();
    final remMonths = ageInMonths % 12;
    return remMonths == 0 ? '$years Years Old' : '$years Yrs $remMonths Mos';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'gender': gender,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'birthWeight': birthWeight,
      'birthHeight': birthHeight,
      'bloodGroup': bloodGroup,
      'allergies': allergies,
      'shareCode': shareCode,
      'clinicCardNumber': clinicCardNumber,
      'avatarColorIndex': avatarColorIndex,
    };
  }

  factory ChildModel.fromJson(Map<String, dynamic> json) {
    return ChildModel(
      id: json['id'] as String,
      name: json['name'] as String,
      gender: json['gender'] as String? ?? 'Male',
      dateOfBirth: DateTime.parse(json['dateOfBirth'] as String),
      birthWeight: (json['birthWeight'] as num).toDouble(),
      birthHeight: (json['birthHeight'] as num).toDouble(),
      bloodGroup: json['bloodGroup'] as String? ?? 'O+',
      allergies: json['allergies'] as String? ?? 'None known',
      shareCode: json['shareCode'] as String? ?? 'BABY-9824',
      clinicCardNumber: json['clinicCardNumber'] as String? ?? 'RW-EPI-2026-0941',
      avatarColorIndex: json['avatarColorIndex'] as int? ?? 0,
    );
  }

  ChildModel copyWith({
    String? id,
    String? name,
    String? gender,
    DateTime? dateOfBirth,
    double? birthWeight,
    double? birthHeight,
    String? bloodGroup,
    String? allergies,
    String? shareCode,
    String? clinicCardNumber,
    int? avatarColorIndex,
  }) {
    return ChildModel(
      id: id ?? this.id,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      birthWeight: birthWeight ?? this.birthWeight,
      birthHeight: birthHeight ?? this.birthHeight,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      allergies: allergies ?? this.allergies,
      shareCode: shareCode ?? this.shareCode,
      clinicCardNumber: clinicCardNumber ?? this.clinicCardNumber,
      avatarColorIndex: avatarColorIndex ?? this.avatarColorIndex,
    );
  }
}
