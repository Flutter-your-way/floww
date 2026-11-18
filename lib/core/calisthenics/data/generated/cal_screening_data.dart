import 'package:floww/core/calisthenics/models/cal_screen.dart';
import 'package:floww/core/calisthenics/models/cal_skill.dart';

class CalScreeningData {
  CalScreeningData._();

  static const String intro =
      'Coaching guidance, not medical advice. A passed rep gate never overrides a failed screen. Retest every 8 weeks, after any injury, and before starting a new high-risk skill.';

  static const List<CalScreen> screens = [
    CalScreen(
      id: 'S0',
      name: 'Health readiness questions',
      how:
          'Ask: chest pain or pressure with activity, fainting/dizziness, known heart or blood-pressure condition, recent surgery, pregnancy, or a doctor who advised against exercise?',
      pass: 'All answers "no"',
      onFail:
          'Show only walking, mobility and gentle UB work; ask the user to get medical clearance first',
      locks: 'All programs beyond walking/mobility until cleared',
      retest: 'Every 6 months',
      retestDays: 180,
    ),
    CalScreen(
      id: 'S1',
      name: 'Wrist extension',
      how:
          'Kneel, hands flat, fingers forward, shoulders over hands, rock gently for 30 s',
      pass: 'No sharp pain; palms stay flat',
      onFail:
          'Start the wrist circuit daily for 4 weeks; use fists or parallettes',
      locks:
          'SK-HS2–4, SK-CR, SK-FS, SK-EL, SK-PL, SK-PP, SK-PH, SK-MU (false grip)',
      retest: '8 weeks',
      retestDays: 56,
    ),
    CalScreen(
      id: 'S2',
      name: 'Shoulder flexion (overhead)',
      how:
          'Back to wall, ribs down, raise arms overhead and touch the wall without arching',
      pass: 'Hands reach the wall with ribs down',
      onFail: 'Wall angels and thoracic extension 2×/day; keep pike work only',
      locks: 'SK-HS3–4, HSPU, SK-PH',
      retest: '8 weeks',
      retestDays: 56,
    ),
    CalScreen(
      id: 'S3',
      name: 'Shoulder extension',
      how:
          'Sit on a chair edge, hands behind you, fingers forward, lower hips 10 cm with shoulder blades down',
      pass:
          'No front-shoulder or biceps-tendon pain; shoulder blades stay down',
      onFail:
          'Use the shoulder extension opener; no end-range hangs; cap dip depth',
      locks:
          'SK-BL (skin the cat, German hang, back lever), SK-HF, SK-MU, deep ring dips',
      retest: '8 weeks',
      retestDays: 56,
    ),
    CalScreen(
      id: 'S4',
      name: 'Deep squat',
      how: 'Heels down, chest up, hold 20 s',
      pass: 'Heels stay down, no knee pain',
      onFail: 'Heel wedge, ankle knee-to-wall, box squats',
      locks: 'Pistol, shrimp, Cossack depth, SK-FS, SK-CR (entry)',
      retest: '8 weeks',
      retestDays: 56,
    ),
    CalScreen(
      id: 'S5',
      name: 'Hip hinge',
      how: 'Soft knees, hips back, flat back, touch mid-shin',
      pass: 'Neutral spine, hamstring tension only',
      onFail: 'Hinge drill and glute bridge only',
      locks: 'Nordic curls, loaded single-leg RDL',
      retest: '8 weeks',
      retestDays: 56,
    ),
    CalScreen(
      id: 'S6',
      name: 'Hypermobility (simplified Beighton, 9 points)',
      how:
          'Palms to floor with straight legs; thumbs to forearm; elbows and knees bend backwards; little fingers back 90°',
      pass: 'Score under 5 of 9',
      onFail:
          'Hypermobile track: shorter holds, no end-range, extra stability work, lock back lever and German hang',
      locks: 'SK-BL, SK-HF, SK-FL beyond advanced tuck (until a coach clears)',
      retest: 'Once; again after injury',
      retestDays: null,
    ),
    CalScreen(
      id: 'S7',
      name: 'Pain and injury history',
      how:
          'Ask: any joint pain ≥3/10 in the last 6 months, current tendon pain, diagnosed injury',
      pass: 'No active pain',
      onFail:
          'Flag the joint; regress related skills 1–2 stages; suggest a professional if pain persists over 2 weeks',
      locks: 'Skills that load that joint',
      retest: 'Every 4 weeks',
      retestDays: 28,
    ),
    CalScreen(
      id: 'S8',
      name: 'Inversion safety',
      how:
          'Ask: glaucoma, retinal problems, uncontrolled high blood pressure, pregnancy, recent head injury',
      pass: 'All "no"',
      onFail: 'Lock inverted positions and head-below-heart work',
      locks: 'SK-IH, free handstand, German hang, rolls, HSPU',
      retest: 'Every 6 months',
      retestDays: 180,
    ),
    CalScreen(
      id: 'S9',
      name: 'Neck',
      how: 'Ask: neck pain, nerve symptoms or a past neck injury',
      pass: 'None',
      onFail: 'Lock rolls, HSPU and dragon flag; keep neutral-neck work',
      locks: 'SK-RL, HSPU, dragon flag',
      retest: 'Every 8 weeks',
      retestDays: 56,
    ),
    CalScreen(
      id: 'S10',
      name: 'Side-plank endurance',
      how: 'Hold a straight side plank on each side',
      pass: '30 s clean each side',
      onFail: 'Side-plank work only',
      locks: 'SK-HF stage 2+',
      retest: '8 weeks',
      retestDays: 56,
    ),
  ];

  static const List<CalSkillLock> locks = [
    CalSkillLock(
      skillId: 'SK-IH',
      screens: ['S8'],
      behaviour: 'Hide the track',
    ),
    CalSkillLock(skillId: 'SK-BS', screens: [], behaviour: 'None'),
    CalSkillLock(
      skillId: 'SK-RL',
      screens: ['S9', 'S8'],
      behaviour: 'Hide the track',
    ),
    CalSkillLock(
      skillId: 'SK-FS',
      screens: ['S1'],
      behaviour: 'Allow with fists/parallettes',
    ),
    CalSkillLock(
      skillId: 'SK-CR',
      screens: ['S1'],
      behaviour: 'Allow with fists/parallettes',
    ),
    CalSkillLock(
      skillId: 'SK-HS1',
      screens: ['S1'],
      behaviour: 'Show wrist prep only',
    ),
    CalSkillLock(
      skillId: 'SK-HS2',
      screens: ['S1', 'S2'],
      behaviour: 'Pike work only',
    ),
    CalSkillLock(
      skillId: 'SK-HS3',
      screens: ['S1', 'S2', 'S8'],
      behaviour: 'Hold at wall work',
    ),
    CalSkillLock(
      skillId: 'SK-HS4',
      screens: ['S1', 'S2', 'S8'],
      behaviour: 'Hold at wall work',
    ),
    CalSkillLock(
      skillId: 'SK-EL',
      screens: ['S1'],
      behaviour: 'Show wrist prep only',
    ),
    CalSkillLock(
      skillId: 'SK-FL',
      screens: ['S7'],
      behaviour: 'Cap volume if elbow pain',
    ),
    CalSkillLock(
      skillId: 'SK-FT',
      screens: ['S7'],
      behaviour: 'Cap volume if elbow pain',
    ),
    CalSkillLock(
      skillId: 'SK-BL',
      screens: ['S3', 'S6', 'S7'],
      behaviour: 'Hide stages 2+; keep stage 1 prep',
    ),
    CalSkillLock(
      skillId: 'SK-PL',
      screens: ['S1', 'S7'],
      behaviour: 'Lean only',
    ),
    CalSkillLock(skillId: 'SK-PP', screens: ['S1', 'S7'], behaviour: 'Hide'),
    CalSkillLock(
      skillId: 'SK-MU',
      screens: ['S1', 'S3', 'S7'],
      behaviour: 'Show high pulls only',
    ),
    CalSkillLock(
      skillId: 'SK-LS',
      screens: ['S1'],
      behaviour: 'Parallettes or floor only',
    ),
    CalSkillLock(
      skillId: 'SK-HF',
      screens: ['S3', 'S6', 'S7', 'S10'],
      behaviour: 'Hide',
    ),
    CalSkillLock(
      skillId: 'SK-PH',
      screens: ['S1', 'S2', 'S8'],
      behaviour: 'Hide',
    ),
    CalSkillLock(
      skillId: 'SK-OP',
      screens: ['S1', 'S7'],
      behaviour: 'Stop at hand-elevated stage',
    ),
    CalSkillLock(
      skillId: 'SK-OC',
      screens: ['S3', 'S7'],
      behaviour: 'Stop at assisted stage',
    ),
  ];
}
