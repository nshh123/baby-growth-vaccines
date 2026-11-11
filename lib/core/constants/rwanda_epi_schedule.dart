class VaccineScheduleItem {
  final String id;
  final String name;
  final String diseaseTarget;
  final int dueAgeDays; // Age in days when due
  final String ageLabel; // e.g. "At Birth", "6 Weeks", "10 Weeks"
  final String route; // e.g. "Intradermal", "Oral drops", "Intramuscular"
  final String description;

  const VaccineScheduleItem({
    required this.id,
    required this.name,
    required this.diseaseTarget,
    required this.dueAgeDays,
    required this.ageLabel,
    required this.route,
    required this.description,
  });
}

class RwandaEpiSchedule {
  static const List<VaccineScheduleItem> defaultSchedule = [
    // At Birth (Day 0)
    VaccineScheduleItem(
      id: 'bcg_0',
      name: 'BCG',
      diseaseTarget: 'Tuberculosis (TB)',
      dueAgeDays: 0,
      ageLabel: 'At Birth',
      route: 'Right Upper Arm (ID)',
      description: 'Single dose protects against severe tuberculosis and tubercular meningitis.',
    ),
    VaccineScheduleItem(
      id: 'opv_0',
      name: 'OPV 0 (Oral Polio)',
      diseaseTarget: 'Poliomyelitis',
      dueAgeDays: 0,
      ageLabel: 'At Birth',
      route: 'Oral (2 drops)',
      description: 'Birth dose administered within first 2 weeks of life.',
    ),

    // 6 Weeks (42 Days)
    VaccineScheduleItem(
      id: 'penta_1',
      name: 'Pentavalent 1',
      diseaseTarget: 'DTP - HepB - Hib',
      dueAgeDays: 42,
      ageLabel: '6 Weeks',
      route: 'Left Thigh (IM)',
      description: 'Protects against Diphtheria, Tetanus, Pertussis, Hepatitis B, and Hib.',
    ),
    VaccineScheduleItem(
      id: 'rota_1',
      name: 'Rotavirus 1',
      diseaseTarget: 'Rotaviral Diarrhea',
      dueAgeDays: 42,
      ageLabel: '6 Weeks',
      route: 'Oral',
      description: 'Protects against severe dehydrating diarrhea caused by rotavirus.',
    ),
    VaccineScheduleItem(
      id: 'pcv_1',
      name: 'PCV 1 (Pneumococcal)',
      diseaseTarget: 'Pneumonia & Meningitis',
      dueAgeDays: 42,
      ageLabel: '6 Weeks',
      route: 'Right Thigh (IM)',
      description: 'Pneumococcal conjugate vaccine against Streptococcus pneumoniae.',
    ),
    VaccineScheduleItem(
      id: 'opv_1',
      name: 'OPV 1 (Oral Polio)',
      diseaseTarget: 'Poliomyelitis',
      dueAgeDays: 42,
      ageLabel: '6 Weeks',
      route: 'Oral (2 drops)',
      description: 'First scheduled booster dose of oral polio.',
    ),

    // 10 Weeks (70 Days)
    VaccineScheduleItem(
      id: 'penta_2',
      name: 'Pentavalent 2',
      diseaseTarget: 'DTP - HepB - Hib',
      dueAgeDays: 70,
      ageLabel: '10 Weeks',
      route: 'Left Thigh (IM)',
      description: 'Second dose of 5-in-1 pediatric vaccine.',
    ),
    VaccineScheduleItem(
      id: 'rota_2',
      name: 'Rotavirus 2',
      diseaseTarget: 'Rotaviral Diarrhea',
      dueAgeDays: 70,
      ageLabel: '10 Weeks',
      route: 'Oral',
      description: 'Second dose of rotavirus oral suspension.',
    ),
    VaccineScheduleItem(
      id: 'pcv_2',
      name: 'PCV 2 (Pneumococcal)',
      diseaseTarget: 'Pneumonia & Meningitis',
      dueAgeDays: 70,
      ageLabel: '10 Weeks',
      route: 'Right Thigh (IM)',
      description: 'Second pneumococcal conjugate immunization.',
    ),

    // 14 Weeks (98 Days)
    VaccineScheduleItem(
      id: 'penta_3',
      name: 'Pentavalent 3',
      diseaseTarget: 'DTP - HepB - Hib',
      dueAgeDays: 98,
      ageLabel: '14 Weeks',
      route: 'Left Thigh (IM)',
      description: 'Third dose completing primary pentavalent series.',
    ),
    VaccineScheduleItem(
      id: 'pcv_3',
      name: 'PCV 3 (Pneumococcal)',
      dueAgeDays: 98,
      diseaseTarget: 'Pneumonia & Meningitis',
      ageLabel: '14 Weeks',
      route: 'Right Thigh (IM)',
      description: 'Third pneumococcal dose completing primary series.',
    ),
    VaccineScheduleItem(
      id: 'ipv_1',
      name: 'IPV (Inactivated Polio)',
      diseaseTarget: 'Poliomyelitis',
      dueAgeDays: 98,
      ageLabel: '14 Weeks',
      route: 'Right Thigh (IM)',
      description: 'Injectable inactivated poliovirus vaccine.',
    ),

    // 9 Months (270 Days)
    VaccineScheduleItem(
      id: 'mr_1',
      name: 'Measles-Rubella 1',
      diseaseTarget: 'Measles & Congenital Rubella',
      dueAgeDays: 270,
      ageLabel: '9 Months',
      route: 'Right Upper Arm (SC)',
      description: 'First dose protecting against measles and rubella.',
    ),
    VaccineScheduleItem(
      id: 'yf_1',
      name: 'Yellow Fever',
      diseaseTarget: 'Yellow Fever Virus',
      dueAgeDays: 270,
      ageLabel: '9 Months',
      route: 'Left Upper Arm (SC)',
      description: 'Single dose life-long protection against yellow fever.',
    ),

    // 15 Months (450 Days)
    VaccineScheduleItem(
      id: 'mr_2',
      name: 'Measles-Rubella 2',
      diseaseTarget: 'Measles & Rubella Booster',
      dueAgeDays: 450,
      ageLabel: '15 Months',
      route: 'Right Upper Arm (SC)',
      description: 'Second booster dose achieving 99% community immunity.',
    ),
  ];
}
