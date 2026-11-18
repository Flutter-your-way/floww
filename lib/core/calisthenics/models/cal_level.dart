enum CalLevel {
  ub(
    'UB',
    'Ultra Beginner',
    1,
    experience: 'Beginner',
    standing: 'Ultra Beginner',
    restGuidance:
        'Rest 90 s between sets. On rest days take an easy 20–30 min walk '
        'and aim for 7–9 h sleep.',
  ),
  bg(
    'BG',
    'Beginner',
    2,
    experience: 'Beginner',
    standing: 'Beginner',
    restGuidance:
        'Rest 90 s on most sets and 120 s on the main lifts. Keep rest days '
        'easy: walking or mobility.',
  ),
  bi(
    'BI',
    'Beginner → Intermediate',
    3,
    experience: 'Intermediate',
    standing: 'Beginner',
    restGuidance:
        'Rest 120–180 s on main strength and skill sets, 45–75 s on '
        'accessories. Keep rest days active but easy.',
  ),
  ia(
    'IA',
    'Intermediate → Advanced',
    4,
    experience: 'Advanced',
    standing: 'Intermediate',
    restGuidance:
        'Rest 120–180 s on main sets. Skill days are about quality, not '
        'fatigue; keep one full rest day.',
  ),
  ad(
    'AD',
    'Advanced',
    5,
    experience: 'Advanced',
    standing: 'Advanced',
    restGuidance:
        'Rest 120–180 s on heavy sets. Zone-2 is active recovery and never '
        'replaces the rest day.',
  );

  const CalLevel(
    this.code,
    this.title,
    this.order, {
    required this.experience,
    required this.standing,
    required this.restGuidance,
  });

  final String code;
  final String title;
  final int order;
  final String experience;
  final String standing;
  final String restGuidance;

  String get label => title;

  CalLevel? get next => order < values.length ? values[order] : null;

  CalLevel? get previous => order > 1 ? values[order - 2] : null;

  bool isAtLeast(CalLevel other) => order >= other.order;

  static CalLevel? fromCode(String? code) {
    for (final level in values) {
      if (level.code == code) return level;
    }
    return null;
  }
}
