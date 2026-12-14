import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/gym/models/gym_profile.dart';
import 'package:floww/core/gym/models/gym_program.dart';
import 'package:floww/core/gym/services/gym_library.dart';

class GymPathways {
  GymPathways._();

  static const int threeDays = 3;
  static const int fourDays = 4;
  static const int checkInWeek = 2;

  static const Map<CalLevel, String> _threeDay = {
    CalLevel.ub: 'GUB-01',
    CalLevel.bg: 'GBG-01',
    CalLevel.bi: 'GBI-01',
    CalLevel.ia: 'GIA-01',
    CalLevel.ad: 'GAD-01',
  };

  static const Map<CalLevel, String> _fourDay = {
    CalLevel.ub: 'GUB-01',
    CalLevel.bg: 'GBG-02',
    CalLevel.bi: 'GBI-02',
    CalLevel.ia: 'GIA-02',
    CalLevel.ad: 'GAD-02',
  };

  static const Map<String, String> _next = {
    'GUB-01': 'GBG-01',
    'GBG-01': 'GBI-01',
    'GBG-02': 'GBI-02',
    'GBI-01': 'GIA-01',
    'GBI-02': 'GIA-02',
    'GIA-01': 'GAD-01',
    'GIA-02': 'GAD-02',
  };

  static bool usesFourDays(int days, GymSplitPreference split) =>
      switch (split) {
        GymSplitPreference.recommended => days >= fourDays,
        GymSplitPreference.fullBody => false,
        GymSplitPreference.upperLower => true,
        GymSplitPreference.pushPullLegs => days >= fourDays,
        GymSplitPreference.broSplit => true,
      };

  static String programIdFor(
    CalLevel level,
    int days, {
    GymSplitPreference split = GymSplitPreference.recommended,
  }) => (usesFourDays(days, split) ? _fourDay : _threeDay)[level]!;

  static GymProgram programFor(
    CalLevel level,
    int days, {
    GymSplitPreference split = GymSplitPreference.recommended,
  }) => GymLibrary.program(programIdFor(level, days, split: split))!;

  static GymProgram programOfProfile(GymProfile profile) =>
      programFor(profile.level, profile.trainingDays, split: profile.split);

  static String? nextProgramId(String programId) => _next[programId];

  static bool isRolling(GymProgram program, int days) =>
      days > 0 && days < program.trainingDays.length;

  static int optionalDays(GymProgram program, int days) =>
      days > program.trainingDays.length
      ? days - program.trainingDays.length
      : 0;

  static String? splitNote(GymSplitPreference split) => switch (split) {
    GymSplitPreference.pushPullLegs =>
      'PPL hits each muscle once a week on 3 days; this plan hits it twice, '
          'which grows it faster.',
    GymSplitPreference.broSplit =>
      "You'll still get your focus muscle days, but every muscle twice a week.",
    _ => null,
  };

  static String? daysNote(GymProgram program, int days) {
    if (isRolling(program, days)) {
      return 'On $days days a week the ${program.trainingDays.length} program '
          'days rotate in order, so progress will be slower.';
    }
    final extra = optionalDays(program, days);
    if (extra > 0) {
      return 'Your other $extra ${extra == 1 ? 'day is' : 'days are'} optional '
          'Zone-2 & mobility, never extra lifting.';
    }
    return null;
  }
}
