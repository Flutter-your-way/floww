import 'package:floww/core/calisthenics/models/cal_principle_item.dart';

class CalPrinciplesCopy {
  CalPrinciplesCopy._();

  static const String title = 'Principles & safety';
  static const String principlesHeading = 'How to train';
  static const String stopRulesHeading = 'Stop rules';

  static const List<CalPrincipleItem> principles = [
    CalPrincipleItem(
      title: 'Progressive overload',
      line: 'Top of the rep range on every set? Move up a step.',
    ),
    CalPrincipleItem(
      title: 'Train each pattern twice a week',
      line: 'Push, pull and legs, at least twice weekly.',
    ),
    CalPrincipleItem(
      title: 'Leave reps in reserve',
      line: 'Stop 2–4 reps short of failure. End holds before form breaks.',
    ),
    CalPrincipleItem(
      title: 'Rest and control',
      line: 'Rest 90 s or more on main sets. Lower slowly, full range.',
    ),
    CalPrincipleItem(
      title: 'Give tendons time',
      line: 'Add straight-arm work slowly, 48 h between hard sessions.',
    ),
    CalPrincipleItem(
      title: 'Skills first, while fresh',
      line: 'Practise skills early in the session. Stop when form slips.',
    ),
    CalPrincipleItem(
      title: 'Pull as much as you push',
      line: 'Match or beat your pushing volume with pulling.',
    ),
    CalPrincipleItem(
      title: 'Deload and retest',
      line: 'Ease off about every 4th week, then retest.',
    ),
  ];

  static const List<String> stopRules = [
    'Sharp joint pain, numbness or tingling: stop and regress.',
    'Pain lasting over 48 h: cut volume until it settles.',
    'Elbow or wrist pain from levers or planche: back off those skills.',
    'Skip inversions with glaucoma, retinal disease or high blood pressure.',
  ];

  static const String disclaimer =
      'General guidance, not medical advice. Get cleared for any medical condition.';
}
