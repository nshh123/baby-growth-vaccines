import 'package:cloud_firestore/cloud_firestore.dart';

class GrowthRecord {
  const GrowthRecord({
    required this.id,
    required this.date,
    required this.weight,
    required this.height,
    this.headCircumference,
    this.notes,
    this.loggedBy,
  });

  final String id;
  final DateTime date;
  final double weight;
  final double height;
  final double? headCircumference;
  final String? notes;
  final String? loggedBy;

  Map<String, dynamic> toMap() => {
        'date': Timestamp.fromDate(date),
        'weight': weight,
        'height': height,
        'headCircumference': headCircumference,
        'notes': notes,
        'loggedBy': loggedBy,
      };

  factory GrowthRecord.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawDate = data['date'];
    return GrowthRecord(
      id: doc.id,
      date: rawDate is Timestamp
          ? rawDate.toDate()
          : DateTime.tryParse(rawDate?.toString() ?? '') ?? DateTime.now(),
      weight: (data['weight'] as num).toDouble(),
      height: (data['height'] as num).toDouble(),
      headCircumference: (data['headCircumference'] as num?)?.toDouble(),
      notes: data['notes'] as String?,
      loggedBy: data['loggedBy'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'weight': weight,
        'height': height,
        'headCircumference': headCircumference,
        'notes': notes,
        'loggedBy': loggedBy,
      };

  factory GrowthRecord.fromJson(Map<String, dynamic> json) => GrowthRecord(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        weight: (json['weight'] as num).toDouble(),
        height: (json['height'] as num).toDouble(),
        headCircumference: (json['headCircumference'] as num?)?.toDouble(),
        notes: json['notes'] as String?,
        loggedBy: json['loggedBy'] as String?,
      );
}
