import 'package:floww/core/gym/models/gym_taxonomy.dart';

class GymScreenCopy {
  const GymScreenCopy({
    required this.screen,
    required this.title,
    required this.how,
    required this.pass,
    required this.onFail,
    required this.locks,
  });

  final GymScreen screen;
  final String title;
  final String how;
  final String pass;
  final String onFail;
  final String locks;

  static const String retest = 'Redo it every 8 weeks.';

  static const List<GymScreenCopy> all = [
    GymScreenCopy(
      screen: GymScreen.s2,
      title: 'Shoulder flexion (overhead)',
      how:
          'Back to a wall, ribs down, raise straight arms overhead and touch '
          'the wall without arching.',
      pass: 'Hands reach the wall with ribs down.',
      onFail:
          'Wall angels and thoracic extension daily; press with the landmine.',
      locks: 'Overhead presses and push press',
    ),
    GymScreenCopy(
      screen: GymScreen.s3,
      title: 'Shoulder extension',
      how:
          'Sit on a bench edge, hands behind, fingers forward, lower the hips '
          '10 cm with shoulder blades down.',
      pass: 'No front-shoulder pain; shoulder blades stay down.',
      onFail:
          'Shoulder-extension opener; dips swap to close-grip push-ups or '
          'pushdowns.',
      locks: 'All dips',
    ),
    GymScreenCopy(
      screen: GymScreen.s4,
      title: 'Deep squat',
      how:
          'Heels down, chest up, hold the bottom of a bodyweight squat for '
          '20 s.',
      pass: 'Heels stay down, no knee pain.',
      onFail:
          'Heel wedge, ankle knee-to-wall, box squats; squat to a box or use '
          'the leg press.',
      locks: 'Barbell back, paused and front squats',
    ),
    GymScreenCopy(
      screen: GymScreen.s5,
      title: 'Hip hinge',
      how: 'Soft knees, push the hips back, flat back, hands to mid-shin.',
      pass: 'Neutral spine, stretch felt in the hamstrings only.',
      onFail:
          'Hinge drill daily; glute bridges, hip thrusts and leg curls until '
          'it passes.',
      locks: 'All deadlifts, RDLs, kettlebell work and Nordic curls',
    ),
    GymScreenCopy(
      screen: GymScreen.s12,
      title: 'Landing readiness',
      how:
          'Balance on one leg for 30 s each side, then 5 slow step-downs from '
          'a low box each leg.',
      pass: 'Steady balance, knees track the toes, no pain.',
      onFail: 'Landing drill and step-ups only.',
      locks: 'Box jumps',
    ),
  ];
}
