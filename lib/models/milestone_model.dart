class MilestoneModel {
  final String id;
  final String childId;
  final String title;
  final String category; // 'Motor', 'Cognitive', 'Social & Emotional', 'Communication'
  final int expectedAgeMonths;
  final bool isCompleted;
  final DateTime? completedDate;
  final String? notes;

  MilestoneModel({
    required this.id,
    required this.childId,
    required this.title,
    required this.category,
    required this.expectedAgeMonths,
    this.isCompleted = false,
    this.completedDate,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'childId': childId,
      'title': title,
      'category': category,
      'expectedAgeMonths': expectedAgeMonths,
      'isCompleted': isCompleted,
      'completedDate': completedDate?.toIso8601String(),
      'notes': notes,
    };
  }

  factory MilestoneModel.fromJson(Map<String, dynamic> json) {
    return MilestoneModel(
      id: json['id'] as String,
      childId: json['childId'] as String,
      title: json['title'] as String,
      category: json['category'] as String? ?? 'Motor',
      expectedAgeMonths: json['expectedAgeMonths'] as int? ?? 2,
      isCompleted: json['isCompleted'] as bool? ?? false,
      completedDate: json['completedDate'] != null
          ? DateTime.parse(json['completedDate'] as String)
          : null,
      notes: json['notes'] as String?,
    );
  }

  MilestoneModel copyWith({
    String? id,
    String? childId,
    String? title,
    String? category,
    int? expectedAgeMonths,
    bool? isCompleted,
    DateTime? completedDate,
    String? notes,
  }) {
    return MilestoneModel(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      title: title ?? this.title,
      category: category ?? this.category,
      expectedAgeMonths: expectedAgeMonths ?? this.expectedAgeMonths,
      isCompleted: isCompleted ?? this.isCompleted,
      completedDate: completedDate ?? this.completedDate,
      notes: notes ?? this.notes,
    );
  }
}
