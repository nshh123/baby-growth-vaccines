import 'package:cloud_firestore/cloud_firestore.dart';

class MilestoneItem {
  const MilestoneItem({
    required this.id,
    required this.title,
    required this.category,
    required this.expectedAgeMonths,
    this.isCompleted = false,
    this.completedDate,
  });

  final String id;
  final String title;
  final String category;
  final int expectedAgeMonths;
  final bool isCompleted;
  final DateTime? completedDate;

  Map<String, dynamic> toMap() => {
        'title': title,
        'category': category,
        'expectedAgeMonths': expectedAgeMonths,
        'isCompleted': isCompleted,
        'completedDate': completedDate != null
            ? Timestamp.fromDate(completedDate!)
            : null,
      };

  factory MilestoneItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawDate = data['completedDate'];
    return MilestoneItem(
      id: doc.id,
      title: (data['title'] ?? '') as String,
      category: (data['category'] ?? 'Motor') as String,
      expectedAgeMonths: (data['expectedAgeMonths'] as num?)?.toInt() ?? 2,
      isCompleted: (data['isCompleted'] ?? false) as bool,
      completedDate: rawDate is Timestamp ? rawDate.toDate() : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'expectedAgeMonths': expectedAgeMonths,
        'isCompleted': isCompleted,
        'completedDate': completedDate?.toIso8601String(),
      };

  factory MilestoneItem.fromJson(Map<String, dynamic> json) => MilestoneItem(
        id: json['id'] as String,
        title: json['title'] as String,
        category: (json['category'] ?? 'Motor') as String,
        expectedAgeMonths: (json['expectedAgeMonths'] as num?)?.toInt() ?? 2,
        isCompleted: (json['isCompleted'] ?? false) as bool,
        completedDate: json['completedDate'] != null
            ? DateTime.tryParse(json['completedDate'] as String)
            : null,
      );

  MilestoneItem copyWith({bool? isCompleted, DateTime? completedDate}) {
    return MilestoneItem(
      id: id,
      title: title,
      category: category,
      expectedAgeMonths: expectedAgeMonths,
      isCompleted: isCompleted ?? this.isCompleted,
      completedDate: completedDate,
    );
  }
}
