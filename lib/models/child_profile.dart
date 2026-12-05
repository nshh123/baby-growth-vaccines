import 'package:cloud_firestore/cloud_firestore.dart';

class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.name,
    required this.gender,
    required this.dateOfBirth,
    required this.birthWeight,
    required this.birthHeight,
    this.bloodGroup = 'O+',
    this.allergies = 'None known',
    required this.shareCode,
    this.clinicCardNumber = 'RW-EPI-2026-0812',
    required this.caregiverUids,
    this.photoUrl,
  });

  final String id;
  final String name;
  final String gender;
  final DateTime dateOfBirth;
  final double birthWeight;
  final double birthHeight;
  final String bloodGroup;
  final String allergies;
  final String shareCode;
  final String clinicCardNumber;
  final List<String> caregiverUids;
  final String? photoUrl;

  int get ageInDays => DateTime.now().difference(dateOfBirth).inDays;
  int get ageInWeeks => (ageInDays / 7).floor();

  int get ageInMonths {
    final now = DateTime.now();
    int months =
        (now.year - dateOfBirth.year) * 12 + now.month - dateOfBirth.month;
    if (now.day < dateOfBirth.day) months--;
    return months < 0 ? 0 : months;
  }

  String get formattedAge {
    final days = ageInDays;
    if (days < 0) return 'Newborn';
    if (days < 14) return '$days Days Old';
    if (days < 90) return '$ageInWeeks Weeks Old';
    if (ageInMonths < 24) return '$ageInMonths Months Old';
    final years = ageInMonths ~/ 12;
    final rem = ageInMonths % 12;
    return rem == 0 ? '$years Years Old' : '$years Yrs $rem Mos';
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'gender': gender,
        'dateOfBirth': Timestamp.fromDate(dateOfBirth),
        'birthWeight': birthWeight,
        'birthHeight': birthHeight,
        'bloodGroup': bloodGroup,
        'allergies': allergies,
        'shareCode': shareCode,
        'clinicCardNumber': clinicCardNumber,
        'caregiverUids': caregiverUids,
        'photoUrl': photoUrl,
      };

  factory ChildProfile.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawDob = data['dateOfBirth'];
    final dob = rawDob is Timestamp
        ? rawDob.toDate()
        : DateTime.tryParse(rawDob?.toString() ?? '') ?? DateTime.now();
    return ChildProfile(
      id: doc.id,
      name: (data['name'] ?? 'Baby') as String,
      gender: (data['gender'] ?? 'Male') as String,
      dateOfBirth: dob,
      birthWeight: (data['birthWeight'] as num?)?.toDouble() ?? 3.3,
      birthHeight: (data['birthHeight'] as num?)?.toDouble() ?? 50.0,
      bloodGroup: (data['bloodGroup'] ?? 'O+') as String,
      allergies: (data['allergies'] ?? 'None known') as String,
      shareCode: (data['shareCode'] ?? 'BABY-9824') as String,
      clinicCardNumber:
          (data['clinicCardNumber'] ?? 'RW-EPI-2026-0812') as String,
      caregiverUids: List<String>.from(data['caregiverUids'] ?? const []),
      photoUrl: data['photoUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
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
        'caregiverUids': caregiverUids,
        'photoUrl': photoUrl,
      };

  factory ChildProfile.fromJson(Map<String, dynamic> json) => ChildProfile(
        id: json['id'] as String,
        name: json['name'] as String,
        gender: (json['gender'] ?? 'Male') as String,
        dateOfBirth: DateTime.parse(json['dateOfBirth'] as String),
        birthWeight: (json['birthWeight'] as num).toDouble(),
        birthHeight: (json['birthHeight'] as num).toDouble(),
        bloodGroup: (json['bloodGroup'] ?? 'O+') as String,
        allergies: (json['allergies'] ?? 'None known') as String,
        shareCode: (json['shareCode'] ?? 'BABY-9824') as String,
        clinicCardNumber:
            (json['clinicCardNumber'] ?? 'RW-EPI-2026-0812') as String,
        caregiverUids: List<String>.from(json['caregiverUids'] ?? const []),
        photoUrl: json['photoUrl'] as String?,
      );

  ChildProfile copyWith({
    String? name,
    String? gender,
    DateTime? dateOfBirth,
    double? birthWeight,
    double? birthHeight,
    String? bloodGroup,
    String? allergies,
    List<String>? caregiverUids,
    String? photoUrl,
  }) {
    return ChildProfile(
      id: id,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      birthWeight: birthWeight ?? this.birthWeight,
      birthHeight: birthHeight ?? this.birthHeight,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      allergies: allergies ?? this.allergies,
      shareCode: shareCode,
      clinicCardNumber: clinicCardNumber,
      caregiverUids: caregiverUids ?? this.caregiverUids,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
