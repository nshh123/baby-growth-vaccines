class CaregiverModel {
  final String id;
  final String childId;
  final String name;
  final String email;
  final String role; // 'Mother', 'Father', 'Guardian', 'Nurse'
  final String permission; // 'Owner', 'Editor', 'Viewer'
  final bool isCurrentUser;
  final DateTime joinedAt;

  CaregiverModel({
    required this.id,
    required this.childId,
    required this.name,
    required this.email,
    required this.role,
    this.permission = 'Editor',
    this.isCurrentUser = false,
    required this.joinedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'childId': childId,
      'name': name,
      'email': email,
      'role': role,
      'permission': permission,
      'isCurrentUser': isCurrentUser,
      'joinedAt': joinedAt.toIso8601String(),
    };
  }

  factory CaregiverModel.fromJson(Map<String, dynamic> json) {
    return CaregiverModel(
      id: json['id'] as String,
      childId: json['childId'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String? ?? 'Parent',
      permission: json['permission'] as String? ?? 'Editor',
      isCurrentUser: json['isCurrentUser'] as bool? ?? false,
      joinedAt: DateTime.parse(json['joinedAt'] as String),
    );
  }

  CaregiverModel copyWith({
    String? id,
    String? childId,
    String? name,
    String? email,
    String? role,
    String? permission,
    bool? isCurrentUser,
    DateTime? joinedAt,
  }) {
    return CaregiverModel(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      permission: permission ?? this.permission,
      isCurrentUser: isCurrentUser ?? this.isCurrentUser,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}
