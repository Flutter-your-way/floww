import 'package:floww/core/calisthenics/models/cal_exercise.dart';
import 'package:floww/core/calisthenics/models/cal_screen.dart';
import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';

enum CalScreenStatus { passed, failed, pending }

class CalTrackAccess {
  const CalTrackAccess({
    this.hidden = false,
    this.maxStage,
    this.redirectSkillId,
    this.replacementId,
    this.volumeShare = 1,
    this.note,
    this.blockers = const [],
  });

  static const CalTrackAccess open = CalTrackAccess();

  final bool hidden;
  final int? maxStage;
  final String? redirectSkillId;
  final String? replacementId;
  final double volumeShare;
  final String? note;
  final List<String> blockers;

  bool get isLimited =>
      hidden ||
      maxStage != null ||
      redirectSkillId != null ||
      replacementId != null;
}

class CalisthenicsScreening {
  CalisthenicsScreening._();

  static const String health = 'S0';
  static const String wrist = 'S1';
  static const String overhead = 'S2';
  static const String extension = 'S3';
  static const String squat = 'S4';
  static const String hinge = 'S5';
  static const String hypermobility = 'S6';
  static const String pain = 'S7';
  static const String inversion = 'S8';
  static const String neck = 'S9';
  static const String sidePlank = 'S10';
  static const String bloodPressure = 'S11';
  static const String landing = 'S12';

  static const double cappedWeightShare = 0.25;

  static const int hypermobileFrontLeverMax = 5;
  static const double elbowVolumeShare = 0.65;

  static const Map<String, List<String>> _jointWords = {
    'Wrist': ['wrist'],
    'Elbow': ['elbow', 'biceps tendon'],
    'Shoulder': ['shoulder'],
    'Neck': ['neck'],
    'Back': ['lumbar', 'back'],
    'Hip': ['hip'],
    'Knee': ['knee'],
    'Ankle': ['ankle'],
  };

  static const String osteoporosisSwapId = 'EX-0112';
  static const List<String> spinalFlexionWords = [
    'crunch',
    'sit-up',
    'twist',
    'v-up',
    'jackknife',
    'toes-to-bar',
    'windshield',
    'tuck-up',
    'leg raise',
  ];

  static bool needsBoneSwap(CalExercise exercise, CalisthenicsProfile profile) {
    if (!profile.screening.hasOsteoporosis) return false;
    final lower = exercise.name.toLowerCase();
    return spinalFlexionWords.any(lower.contains);
  }

  static const Map<String, List<String>> _exerciseLocks = {
    overhead: ['hspu', 'handstand push-up'],
    extension: ['ring dip', 'skin the cat', 'german hang'],
    squat: ['pistol', 'shrimp', 'cossack'],
    hinge: ['nordic', 'single-leg rdl'],
    inversion: [
      'inverted hang',
      'freestanding handstand',
      'german hang',
      ' roll',
      'hspu',
    ],
    neck: [' roll', 'hspu', 'dragon flag'],
  };

  static CalScreenStatus statusOf(String id, CalisthenicsProfile profile) {
    final saved = profile.state.screens[id];
    if (saved != null) {
      return saved.passed ? CalScreenStatus.passed : CalScreenStatus.failed;
    }
    if (id == health && profile.healthAnswered) {
      return profile.isHealthCleared
          ? CalScreenStatus.passed
          : CalScreenStatus.failed;
    }
    if (id == inversion && profile.risksAnswered) {
      return profile.hasInversionRisk
          ? CalScreenStatus.failed
          : CalScreenStatus.passed;
    }
    if (id == neck && profile.risksAnswered) {
      return profile.hasNeckRisk
          ? CalScreenStatus.failed
          : CalScreenStatus.passed;
    }
    if (id == bloodPressure && profile.healthAnswered) {
      return profile.limitsEffort
          ? CalScreenStatus.failed
          : CalScreenStatus.passed;
    }
    if (id == pain && profile.painAnswered) {
      return profile.painJoints.isEmpty
          ? CalScreenStatus.passed
          : CalScreenStatus.failed;
    }
    return CalScreenStatus.pending;
  }

  static bool isDue(
    CalScreen screen,
    CalisthenicsProfile profile,
    DateTime now,
  ) {
    final saved = profile.state.screens[screen.id];
    final days = screen.retestDays;
    if (saved == null) {
      return statusOf(screen.id, profile) == CalScreenStatus.pending;
    }
    if (days == null) return false;
    return now.difference(saved.date).inDays >= days;
  }

  static List<CalScreen> pendingOf(CalisthenicsProfile profile) => [
    for (final screen in CalisthenicsLibrary.screens)
      if (statusOf(screen.id, profile) == CalScreenStatus.pending) screen,
  ];

  static List<CalScreen> dueOf(CalisthenicsProfile profile, DateTime now) => [
    for (final screen in CalisthenicsLibrary.screens)
      if (isDue(screen, profile, now)) screen,
  ];

  static bool isRestricted(CalisthenicsProfile profile) =>
      statusOf(health, profile) == CalScreenStatus.failed;

  static Set<String> jointsOf(String text) {
    final lower = text.toLowerCase();
    return {
      for (final entry in _jointWords.entries)
        if (entry.value.any(lower.contains)) entry.key,
    };
  }

  static bool loadsPainfulJoint(String text, CalisthenicsProfile profile) =>
      jointsOf(text).any(profile.painJoints.contains);

  static bool _passed(
    String screen,
    String skillId,
    CalisthenicsProfile profile,
  ) {
    if (screen == pain) {
      final skill = CalisthenicsLibrary.skill(skillId);
      final status = statusOf(pain, profile);
      if (status == CalScreenStatus.pending) return false;
      return skill == null || !loadsPainfulJoint(skill.jointStress, profile);
    }
    return statusOf(screen, profile) == CalScreenStatus.passed;
  }

  static CalTrackAccess accessOf(String skillId, CalisthenicsProfile profile) {
    final lock = CalisthenicsLibrary.lockOf(skillId);
    final blockers = [
      for (final screen in lock?.screens ?? const <String>[])
        if (!_passed(screen, skillId, profile)) screen,
    ];
    final behaviourBlockers = skillId == 'SK-FL'
        ? [
            for (final screen in blockers)
              if (screen != hypermobility) screen,
          ]
        : blockers;
    var access = behaviourBlockers.isEmpty
        ? CalTrackAccess.open
        : _behaviourOf(skillId, lock!.behaviour, behaviourBlockers, profile);
    if (skillId == 'SK-FL' &&
        statusOf(hypermobility, profile) == CalScreenStatus.failed) {
      access = _capped(access, hypermobileFrontLeverMax, blockers, profile);
    }
    return access;
  }

  static CalTrackAccess _capped(
    CalTrackAccess access,
    int maxStage,
    List<String> blockers,
    CalisthenicsProfile profile,
  ) {
    final current = access.maxStage;
    return CalTrackAccess(
      hidden: access.hidden,
      maxStage: current == null || current > maxStage ? maxStage : current,
      redirectSkillId: access.redirectSkillId,
      replacementId: access.replacementId,
      volumeShare: access.volumeShare,
      note:
          access.note ??
          'Hypermobile track: shorter holds, no end range, beyond advanced '
              'tuck only once a coach clears you.',
      blockers: blockers,
    );
  }

  static CalTrackAccess _behaviourOf(
    String skillId,
    String behaviour,
    List<String> blockers,
    CalisthenicsProfile profile,
  ) {
    final reason = 'Locked until ${blockers.join(', ')} pass: $behaviour.';
    return switch (skillId) {
      'SK-FS' || 'SK-CR' => CalTrackAccess(
        note: 'Use fists or parallettes until ${blockers.join(', ')} pass.',
        blockers: blockers,
      ),
      'SK-LS' => CalTrackAccess(
        note: 'Parallettes or floor only until ${blockers.join(', ')} pass.',
        blockers: blockers,
      ),
      'SK-HS1' => CalTrackAccess(
        replacementId: 'EX-0254',
        note: reason,
        blockers: blockers,
      ),
      'SK-EL' => CalTrackAccess(maxStage: 1, note: reason, blockers: blockers),
      'SK-HS2' => CalTrackAccess(
        replacementId: 'EX-0191',
        note: reason,
        blockers: blockers,
      ),
      'SK-HS3' || 'SK-HS4' => CalTrackAccess(
        redirectSkillId: 'SK-HS2',
        note: reason,
        blockers: blockers,
      ),
      'SK-FL' || 'SK-FT'
          when statusOf(pain, profile) == CalScreenStatus.pending =>
        CalTrackAccess(
          note:
              'Answer the pain screen (S7) so WAVE can manage elbow load on '
              'this lever.',
          blockers: blockers,
        ),
      'SK-FL' || 'SK-FT' => CalTrackAccess(
        volumeShare: elbowVolumeShare,
        note:
            'Elbow pain flagged: hold volume cut by a third. See a physio if '
            'it lasts more than 2 weeks.',
        blockers: blockers,
      ),
      'SK-BL' => CalTrackAccess(maxStage: 1, note: reason, blockers: blockers),
      'SK-PL' => CalTrackAccess(maxStage: 2, note: reason, blockers: blockers),
      'SK-MU' => CalTrackAccess(maxStage: 1, note: reason, blockers: blockers),
      'SK-OP' ||
      'SK-OC' => CalTrackAccess(maxStage: 3, note: reason, blockers: blockers),
      _ => CalTrackAccess(hidden: true, note: reason, blockers: blockers),
    };
  }

  static String? exerciseBlockOf(
    CalExercise exercise,
    CalisthenicsProfile profile,
  ) {
    final name = ' ${exercise.name.toLowerCase()}';
    for (final entry in _exerciseLocks.entries) {
      if (statusOf(entry.key, profile) != CalScreenStatus.failed) continue;
      if (entry.value.any(name.contains)) {
        final screen = CalisthenicsLibrary.screen(entry.key);
        return '${entry.key} ${screen?.name ?? ''}'.trim();
      }
    }
    if (profile.isPregnant) {
      final lower = exercise.name.toLowerCase();
      if (lower.contains('hollow') ||
          lower.contains('dragon flag') ||
          lower.contains('handstand') ||
          lower.contains('inverted')) {
        return 'Pregnancy / postpartum';
      }
    }
    return null;
  }

  static int stageShiftOf(String skillId, CalisthenicsProfile profile) {
    final skill = CalisthenicsLibrary.skill(skillId);
    if (skill == null) return 0;
    return loadsPainfulJoint(skill.jointStress, profile) ? -1 : 0;
  }

  static bool failsLanding(CalisthenicsProfile profile) =>
      statusOf(landing, profile) == CalScreenStatus.failed;

  static double? weightCapOf(CalisthenicsProfile profile) {
    final bodyweight = profile.bodyweightKg;
    if (bodyweight == null) return null;
    return statusOf(bloodPressure, profile) == CalScreenStatus.failed
        ? bodyweight * cappedWeightShare
        : null;
  }

  static List<String> placementScreensOf(CalisthenicsProfile profile) {
    final joints = {...profile.painJoints, ...profile.pastPainJoints};
    final ids = <String>{
      for (final joint in joints)
        for (final hold in CalisthenicsLibrary.jointHolds)
          if (_sameJoint(hold.joint, joint)) ...hold.screens,
    };
    return [
      for (final screen in CalisthenicsLibrary.screens)
        if (ids.contains(screen.id) &&
            statusOf(screen.id, profile) != CalScreenStatus.passed)
          screen.id,
    ];
  }

  static bool _sameJoint(String hold, String joint) {
    final a = hold.toLowerCase();
    final b = joint.toLowerCase();
    return a == b || a.contains(b) || b.contains(a);
  }

  static bool isHypermobile(CalisthenicsProfile profile) =>
      statusOf(hypermobility, profile) == CalScreenStatus.failed;
}
