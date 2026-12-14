enum GymBlock {
  prehab('Prehab'),
  power('Power'),
  strength('Strength'),
  accessory('Accessory'),
  core('Core'),
  grip('Grip'),
  conditioning('Conditioning'),
  mobility('Mobility');

  const GymBlock(this.label);

  final String label;
}

enum GymPattern {
  push(isHard: true),
  pull(isHard: true),
  legs(isHard: true),
  core(isHard: true),
  grip(isHard: true),
  power(),
  prep(),
  conditioning(),
  mobility();

  const GymPattern({this.isHard = false});

  final bool isHard;
}

enum GymUnit {
  reps('reps'),
  repsPerSide('reps/side', perSide: true),
  seconds('s', isDuration: true),
  secondsPerSide('s/side', isDuration: true, perSide: true),
  minutes('min', isDuration: true, secondsEach: 60),
  stepsPerSide('steps/side', perSide: true);

  const GymUnit(
    this.code, {
    this.isDuration = false,
    this.perSide = false,
    this.secondsEach = 1,
  });

  final String code;
  final bool isDuration;
  final bool perSide;
  final int secondsEach;

  int secondsOf(int value) => isDuration ? value * secondsEach : value;
}

enum GymLoadTag {
  sp('SP', neverBackToBack: true),
  kn('KN'),
  oh('OH'),
  ef('EF', neverBackToBack: true);

  const GymLoadTag(this.code, {this.neverBackToBack = false});

  final String code;
  final bool neverBackToBack;
}

enum GymType {
  full('Full Gym'),
  basic('Basic Gym'),
  home('Home Gym');

  const GymType(this.label);

  final String label;

  static GymType of(Object? answer) {
    for (final type in values) {
      if (type.label == answer) return type;
    }
    return GymType.full;
  }
}

enum GymScreen { s2, s3, s4, s5, s11, s12 }

enum GymJoint {
  shoulder('Shoulder'),
  elbow('Elbow'),
  wrist('Wrist'),
  knee('Knee'),
  lowerBack('Back'),
  neck('Neck'),
  other('Other');

  const GymJoint(this.answer);

  final String answer;

  static GymJoint? of(String answer) {
    for (final joint in values) {
      if (joint.answer == answer) return joint;
    }
    return null;
  }
}
