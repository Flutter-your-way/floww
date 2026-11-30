enum CalBlock {
  prehab('Prehab'),
  power('Power'),
  skill('Skill'),
  strength('Strength'),
  accessory('Accessory'),
  core('Core'),
  conditioning('Conditioning'),
  mobility('Mobility'),
  test('Test');

  const CalBlock(this.label);

  final String label;

  bool get isFresh => this == skill || this == power;

  bool get isDroppable => this == accessory || this == core;

  bool get isOptionalLayer => this == conditioning || this == mobility;
}

enum CalPattern {
  push('Push'),
  pull('Pull'),
  legs('Legs'),
  core('Core'),
  skill('Skill'),
  prep('Prep'),
  conditioning('Conditioning'),
  mobility('Mobility'),
  test('Test');

  const CalPattern(this.label);

  final String label;

  bool get isHardSet =>
      this == push || this == pull || this == legs || this == core;
}

enum CalUnit {
  reps('reps', 'reps'),
  repsPerSide('reps/side', 'reps per side'),
  seconds('s', 'seconds'),
  secondsPerSide('s/side', 'seconds per side'),
  minutes('min', 'minutes'),
  steps('steps', 'steps'),
  attempts('attempts', 'attempts');

  const CalUnit(this.code, this.label);

  final String code;
  final String label;

  bool get isTimed => this == seconds || this == secondsPerSide;

  bool get isPerSide => this == repsPerSide || this == secondsPerSide;

  bool get isDuration => isTimed || this == minutes;

  int secondsOf(num value) => this == minutes
      ? (value * Duration.secondsPerMinute).round()
      : value.round();
}

enum CalCategory {
  push('Push'),
  pull('Pull'),
  legs('Legs'),
  core('Core'),
  skill('Skill'),
  prehab('Prehab'),
  assessment('Assessment'),
  conditioning('Conditioning'),
  mobility('Mobility'),
  other('Other');

  const CalCategory(this.label);

  final String label;
}

enum CalExerciseType {
  dynamicStrength('Dynamic strength'),
  isometricHold('Isometric hold'),
  power('Power'),
  prehabMobility('Prehab / mobility'),
  skillHold('Skill hold / movement'),
  skillMovement('Skill movement'),
  test('Test'),
  eccentric('Eccentric strength'),
  aerobic('Aerobic');

  const CalExerciseType(this.label);

  final String label;
}

enum CalLoadTag {
  sa('SA', 'Straight-arm tendon load'),
  se('SE', 'Shoulder-extension load'),
  wr('WR', 'High wrist-extension load'),
  ef('EF', 'Heavy elbow-flexor load'),
  sd('SD', 'Shoulder depression / support');

  const CalLoadTag(this.code, this.label);

  final String code;
  final String label;

  bool get isCapped => this != sd;

  bool get blocksConsecutiveDays => this == se || this == ef;

  static CalLoadTag? fromCode(String code) {
    for (final tag in values) {
      if (tag.code == code) return tag;
    }
    return null;
  }
}

enum CalSlotType {
  sa('SA', 'Straight-arm'),
  se('SE', 'Shoulder-extension'),
  wr('WR', 'Wrist'),
  ef('EF', 'Heavy-pulling'),
  sd('SD', 'Support-hold'),
  nl('NL', 'No-load prep');

  const CalSlotType(this.code, this.label);

  final String code;
  final String label;

  static CalSlotType? ofSlot(String? slot) {
    if (slot == null) return null;
    for (final type in values) {
      if (slot.startsWith('${type.code}-')) return type;
    }
    return null;
  }
}

enum CalRoutinePhase {
  raise('Warm-up 1 · Raise'),
  jointPrep('Warm-up 2 · Joint prep'),
  specific('Warm-up 3 · Specific'),
  rampUp('Warm-up 4 · Ramp-up'),
  coolDown('Cooldown');

  const CalRoutinePhase(this.label);

  final String label;

  bool get isWarmUp => this != coolDown;
}
