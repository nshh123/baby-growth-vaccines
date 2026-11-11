class WhoGrowthPoint {
  final double month; // Age in months (0, 1, 2, 3, etc.)
  final double p3;    // 3rd percentile (-2 SD, lower normal bound)
  final double p50;   // 50th percentile (Median)
  final double p97;   // 97th percentile (+2 SD, upper normal bound)

  const WhoGrowthPoint({
    required this.month,
    required this.p3,
    required this.p50,
    required this.p97,
  });
}

class WhoGrowthStandards {
  // WHO Weight-for-age (Boys, 0 - 24 months, in kg)
  static const List<WhoGrowthPoint> boysWeightForAge = [
    WhoGrowthPoint(month: 0, p3: 2.5, p50: 3.3, p97: 4.4),
    WhoGrowthPoint(month: 1, p3: 3.4, p50: 4.5, p97: 5.8),
    WhoGrowthPoint(month: 2, p3: 4.3, p50: 5.6, p97: 7.1),
    WhoGrowthPoint(month: 3, p3: 5.0, p50: 6.4, p97: 8.0),
    WhoGrowthPoint(month: 4, p3: 5.6, p50: 7.0, p97: 8.7),
    WhoGrowthPoint(month: 6, p3: 6.4, p50: 7.9, p97: 9.8),
    WhoGrowthPoint(month: 9, p3: 7.1, p50: 8.9, p97: 11.0),
    WhoGrowthPoint(month: 12, p3: 7.7, p50: 9.6, p97: 12.0),
    WhoGrowthPoint(month: 18, p3: 8.8, p50: 10.9, p97: 13.7),
    WhoGrowthPoint(month: 24, p3: 9.7, p50: 12.2, p97: 15.3),
  ];

  // WHO Weight-for-age (Girls, 0 - 24 months, in kg)
  static const List<WhoGrowthPoint> girlsWeightForAge = [
    WhoGrowthPoint(month: 0, p3: 2.4, p50: 3.2, p97: 4.2),
    WhoGrowthPoint(month: 1, p3: 3.2, p50: 4.2, p97: 5.5),
    WhoGrowthPoint(month: 2, p3: 3.9, p50: 5.1, p97: 6.6),
    WhoGrowthPoint(month: 3, p3: 4.5, p50: 5.8, p97: 7.5),
    WhoGrowthPoint(month: 4, p3: 5.0, p50: 6.4, p97: 8.2),
    WhoGrowthPoint(month: 6, p3: 5.7, p50: 7.3, p97: 9.3),
    WhoGrowthPoint(month: 9, p3: 6.5, p50: 8.2, p97: 10.5),
    WhoGrowthPoint(month: 12, p3: 7.0, p50: 8.9, p97: 11.5),
    WhoGrowthPoint(month: 18, p3: 8.1, p50: 10.2, p97: 13.2),
    WhoGrowthPoint(month: 24, p3: 9.0, p50: 11.5, p97: 14.8),
  ];

  // WHO Length/Height-for-age (Boys, 0 - 24 months, in cm)
  static const List<WhoGrowthPoint> boysHeightForAge = [
    WhoGrowthPoint(month: 0, p3: 46.3, p50: 49.9, p97: 53.4),
    WhoGrowthPoint(month: 1, p3: 50.8, p50: 54.7, p97: 58.6),
    WhoGrowthPoint(month: 2, p3: 54.4, p50: 58.4, p97: 62.4),
    WhoGrowthPoint(month: 3, p3: 57.3, p50: 61.4, p97: 65.5),
    WhoGrowthPoint(month: 4, p3: 59.7, p50: 63.9, p97: 68.0),
    WhoGrowthPoint(month: 6, p3: 63.3, p50: 67.6, p97: 71.9),
    WhoGrowthPoint(month: 9, p3: 67.7, p50: 72.0, p97: 76.5),
    WhoGrowthPoint(month: 12, p3: 71.0, p50: 75.7, p97: 80.5),
    WhoGrowthPoint(month: 18, p3: 76.9, p50: 82.3, p97: 87.7),
    WhoGrowthPoint(month: 24, p3: 81.7, p50: 87.8, p97: 93.9),
  ];

  // WHO Length/Height-for-age (Girls, 0 - 24 months, in cm)
  static const List<WhoGrowthPoint> girlsHeightForAge = [
    WhoGrowthPoint(month: 0, p3: 45.6, p50: 49.1, p97: 52.7),
    WhoGrowthPoint(month: 1, p3: 49.8, p50: 53.7, p97: 57.6),
    WhoGrowthPoint(month: 2, p3: 53.0, p50: 57.1, p97: 61.1),
    WhoGrowthPoint(month: 3, p3: 55.6, p50: 59.8, p97: 64.0),
    WhoGrowthPoint(month: 4, p3: 57.8, p50: 62.1, p97: 66.4),
    WhoGrowthPoint(month: 6, p3: 61.2, p50: 65.7, p97: 70.3),
    WhoGrowthPoint(month: 9, p3: 65.3, p50: 70.1, p97: 75.0),
    WhoGrowthPoint(month: 12, p3: 68.9, p50: 74.0, p97: 79.2),
    WhoGrowthPoint(month: 18, p3: 74.9, p50: 80.7, p97: 86.5),
    WhoGrowthPoint(month: 24, p3: 80.0, p50: 86.4, p97: 92.9),
  ];

  static List<WhoGrowthPoint> getWeightCurve(String gender) {
    return gender.toLowerCase() == 'female' || gender.toLowerCase() == 'girl'
        ? girlsWeightForAge
        : boysWeightForAge;
  }

  static List<WhoGrowthPoint> getHeightCurve(String gender) {
    return gender.toLowerCase() == 'female' || gender.toLowerCase() == 'girl'
        ? girlsHeightForAge
        : boysHeightForAge;
  }
}
