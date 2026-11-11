class MeasurementModel {
  final String id;
  final String childId;
  final DateTime date;
  final double weight; // kg
  final double height; // cm
  final double? headCircumference; // cm
  final String? notes;

  MeasurementModel({
    required this.id,
    required this.childId,
    required this.date,
    required this.weight,
    required this.height,
    this.headCircumference,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'childId': childId,
      'date': date.toIso8601String(),
      'weight': weight,
      'height': height,
      'headCircumference': headCircumference,
      'notes': notes,
    };
  }

  factory MeasurementModel.fromJson(Map<String, dynamic> json) {
    return MeasurementModel(
      id: json['id'] as String,
      childId: json['childId'] as String,
      date: DateTime.parse(json['date'] as String),
      weight: (json['weight'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      headCircumference: json['headCircumference'] != null
          ? (json['headCircumference'] as num).toDouble()
          : null,
      notes: json['notes'] as String?,
    );
  }

  MeasurementModel copyWith({
    String? id,
    String? childId,
    DateTime? date,
    double? weight,
    double? height,
    double? headCircumference,
    String? notes,
  }) {
    return MeasurementModel(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      date: date ?? this.date,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      headCircumference: headCircumference ?? this.headCircumference,
      notes: notes ?? this.notes,
    );
  }
}
