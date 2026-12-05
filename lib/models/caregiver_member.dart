import 'package:cloud_firestore/cloud_firestore.dart';

class CaregiverMember {
  const CaregiverMember({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.permission,
    required this.joinedAt,
  });

  final String uid;
  final String name;
  final String email;
  final String role;
  final String permission;
  final DateTime joinedAt;

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'role': role,
        'permission': permission,
        'joinedAt': Timestamp.fromDate(joinedAt),
      };

  factory CaregiverMember.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawDate = data['joinedAt'];
    return CaregiverMember(
      uid: doc.id,
      name: (data['name'] ?? 'Caregiver') as String,
      email: (data['email'] ?? '') as String,
      role: (data['role'] ?? 'Parent') as String,
      permission: (data['permission'] ?? 'Editor') as String,
      joinedAt: rawDate is Timestamp
          ? rawDate.toDate()
          : DateTime.tryParse(rawDate?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'name': name,
        'email': email,
        'role': role,
        'permission': permission,
        'joinedAt': joinedAt.toIso8601String(),
      };

  factory CaregiverMember.fromJson(Map<String, dynamic> json) =>
      CaregiverMember(
        uid: json['uid'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        role: (json['role'] ?? 'Parent') as String,
        permission: (json['permission'] ?? 'Editor') as String,
        joinedAt: DateTime.parse(json['joinedAt'] as String),
      );
}
