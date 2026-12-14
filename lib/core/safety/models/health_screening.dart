enum BloodPressureControl { controlled, uncontrolled, unsure }

class HealthScreening {
  const HealthScreening({
    this.isComplete = false,
    this.heartCondition = false,
    this.highBloodPressure = false,
    this.bloodPressure,
    this.chestPain = false,
    this.dizziness = false,
    this.chronicCondition = false,
    this.jointProblem = false,
    this.supervisedOnly = false,
    this.recentSurgery = false,
    this.pregnant = false,
    this.conditions = const [],
    this.inversionRisk = false,
    this.neckRisk = false,
    this.legacyFlags = const [],
  });

  static const HealthScreening empty = HealthScreening();

  static const String yes = 'Yes';
  static const String no = 'No';
  static const String noneOption = 'None';

  static const String heartId = 'parq_heart';
  static const String chestPainId = 'parq_chest_pain';
  static const String dizzyId = 'parq_dizzy';
  static const String chronicId = 'parq_chronic';
  static const String jointId = 'parq_joint';
  static const String supervisedId = 'parq_supervised';
  static const String surgeryId = 'parq_surgery';
  static const String pregnantId = 'parq_pregnant';
  static const String heartTypeId = 'parq_heart_type';
  static const String bloodPressureId = 'bp_controlled';
  static const String conditionsId = 'health_conditions';
  static const String calisthenicsRisksId = 'cal_health';

  static const List<String> partAIds = [
    heartId,
    chestPainId,
    dizzyId,
    chronicId,
    jointId,
    supervisedId,
    surgeryId,
    pregnantId,
  ];

  static const String heartConditionOption = 'Heart condition';
  static const String bloodPressureOption = 'High blood pressure';
  static const String bothOption = 'Both';
  static const List<String> heartTypeOptions = [
    heartConditionOption,
    bloodPressureOption,
    bothOption,
  ];

  static const String controlledOption = 'Yes';
  static const String uncontrolledOption = 'No';
  static const String unsureOption = 'Not sure';
  static const List<String> bloodPressureOptions = [
    controlledOption,
    uncontrolledOption,
    unsureOption,
  ];

  static const String diabetes = 'Diabetes';
  static const String thyroid = 'Thyroid';
  static const String pcos = 'PCOS';
  static const String asthma = 'Asthma';
  static const String osteoporosis = 'Osteoporosis / low bone density';
  static const String kidneyDisease = 'Kidney disease';
  static const String otherCondition = 'Other';
  static const List<String> conditionOptions = [
    diabetes,
    thyroid,
    pcos,
    asthma,
    osteoporosis,
    kidneyDisease,
    otherCondition,
  ];

  static const String glaucoma = 'Glaucoma or retinal problems';
  static const String headInjury = 'A recent head injury';
  static const String neckIssue =
      'Neck pain, nerve symptoms or a past neck injury';
  static const List<String> calisthenicsRiskOptions = [
    noneOption,
    glaucoma,
    headInjury,
    neckIssue,
  ];

  static const List<String> _legacyClearanceWords = [
    'chest pain',
    'fainting',
    'heart',
    'recent surgery',
    'pregnant',
    'advised against',
  ];

  static const double standardMaxDeficit = 0.20;
  static const double conditionMaxDeficit = 0.10;
  static const double kidneyProteinPerKg = 0.8;
  static const int controlledBloodPressureMaxRpe = 8;

  final bool isComplete;
  final bool heartCondition;
  final bool highBloodPressure;
  final BloodPressureControl? bloodPressure;
  final bool chestPain;
  final bool dizziness;
  final bool chronicCondition;
  final bool jointProblem;
  final bool supervisedOnly;
  final bool recentSurgery;
  final bool pregnant;
  final List<String> conditions;
  final bool inversionRisk;
  final bool neckRisk;
  final List<String> legacyFlags;

  factory HealthScreening.fromAnswers(Map<String, dynamic> answers) {
    bool flag(String id) => answers[id] == yes;
    final complete = partAIds.every((id) => answers[id] is String);
    final heartType = answers[heartTypeId];
    final heart = flag(heartId);
    final conditions = _listOf(answers[conditionsId]);
    final risks = _listOf(answers[calisthenicsRisksId]);
    return HealthScreening(
      isComplete: complete,
      heartCondition:
          heart &&
          (heartType == heartConditionOption ||
              heartType == bothOption ||
              heartType is! String),
      highBloodPressure:
          heart &&
          (heartType == bloodPressureOption || heartType == bothOption),
      bloodPressure: _controlOf(answers[bloodPressureId]),
      chestPain: flag(chestPainId),
      dizziness: flag(dizzyId),
      chronicCondition: flag(chronicId),
      jointProblem: flag(jointId),
      supervisedOnly: flag(supervisedId),
      recentSurgery: flag(surgeryId),
      pregnant: flag(pregnantId),
      conditions: [
        for (final item in conditions)
          if (item != noneOption) item,
      ],
      inversionRisk: risks.contains(glaucoma) || risks.contains(headInjury),
      neckRisk: risks.contains(neckIssue),
      legacyFlags: complete
          ? const []
          : [
              for (final item in risks)
                if (_isLegacyClearance(item)) item,
            ],
    );
  }

  static bool _isLegacyClearance(String item) {
    final lower = item.toLowerCase();
    return _legacyClearanceWords.any(lower.contains);
  }

  static BloodPressureControl? _controlOf(Object? value) => switch (value) {
    controlledOption => BloodPressureControl.controlled,
    uncontrolledOption => BloodPressureControl.uncontrolled,
    unsureOption => BloodPressureControl.unsure,
    _ => null,
  };

  static List<String> _listOf(Object? value) => [
    if (value is List)
      for (final item in value)
        if (item is String) item,
  ];

  static bool asksHeartType(Map<String, dynamic> answers) =>
      answers[heartId] == yes;

  static bool asksBloodPressure(Map<String, dynamic> answers) =>
      asksHeartType(answers) &&
      (answers[heartTypeId] == bloodPressureOption ||
          answers[heartTypeId] == bothOption);

  static bool asksConditions(Map<String, dynamic> answers) =>
      answers[chronicId] == yes;

  bool get bloodPressureNeedsClearance =>
      highBloodPressure && bloodPressure != BloodPressureControl.controlled;

  bool get needsClearance =>
      heartCondition ||
      chestPain ||
      dizziness ||
      supervisedOnly ||
      recentSurgery ||
      pregnant ||
      bloodPressureNeedsClearance ||
      legacyFlags.isNotEmpty;

  bool get limitsEffort =>
      highBloodPressure && bloodPressure == BloodPressureControl.controlled;

  bool get hasConditions => conditions.isNotEmpty;

  bool get hasKidneyDisease => conditions.contains(kidneyDisease);

  bool get hasOsteoporosis => conditions.contains(osteoporosis);

  bool get hasDiabetes => conditions.contains(diabetes);

  bool get hasAsthma => conditions.contains(asthma);

  List<String> get sessionNotes => [
    if (hasDiabetes)
      'Diabetes: check your glucose before you start, keep fast carbs '
          'within reach, and lift before any cardio.',
    if (hasAsthma)
      'Asthma: inhaler within reach, do the full warm-up, and stop if you '
          'start to wheeze.',
    if (hasOsteoporosis)
      'Low bone density: no crunches, twists or jumps; floor lifts start '
          'from blocks.',
    if (hasConditions) 'Top sets and max tests wait until a doctor clears you.',
  ];

  bool get holdsMaxEfforts => limitsEffort || hasConditions || pregnant;

  double get maxDeficitShare {
    if (pregnant) return 0;
    if (hasConditions || needsClearance) return conditionMaxDeficit;
    return standardMaxDeficit;
  }

  double? get proteinPerKgCap => hasKidneyDisease ? kidneyProteinPerKg : null;

  bool get needsDoctorNote =>
      needsClearance || limitsEffort || hasConditions || jointProblem;

  List<String> get clearanceReasons => [
    if (heartCondition) 'a heart condition',
    if (chestPain) 'chest pain',
    if (dizziness) 'dizziness or fainting',
    if (supervisedOnly) 'a doctor advising supervised activity only',
    if (recentSurgery) 'surgery in the last 6 months',
    if (pregnant) 'pregnancy or a recent birth',
    if (bloodPressureNeedsClearance) 'blood pressure that needs checking',
    for (final item in legacyFlags) item.toLowerCase(),
  ];

  List<String> get notes => [
    if (needsClearance)
      'Check with your doctor before hard training. Until they clear you, '
          'WAVE keeps you to walking and mobility.',
    if (limitsEffort)
      'Blood pressure: every set stays at or below 8/10 effort, breathe '
          'through every rep, and no max tests or push press.',
    if (pregnant)
      'Pregnancy: your clinician sets the targets. No calorie deficit, '
          'effort around 6–7/10, no breath-holding, inversions or max lifts.',
    if (hasKidneyDisease)
      'Kidney disease: protein is set to 0.8 g per kg. Please confirm it '
          'with your doctor.',
    if (hasConditions && !hasKidneyDisease)
      'Health condition noted: your plan stays at a moderate effort and '
          'the calorie deficit is capped at 10% until a doctor clears you.',
    if (jointProblem)
      'Joint or bone problem noted: WAVE protects that area and checks it on '
          'day 1.',
  ];
}
