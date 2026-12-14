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
          'Ask (PAR-Q+ style): 1) a heart condition or high blood pressure ever diagnosed? 2) chest pain at rest, in daily life or with activity? 3) dizziness, loss of balance or fainting in the last 12 months? 4) another chronic condition, or medicines for one? 5) a bone, joint or soft-tissue problem that activity makes worse? 6) a doctor said only supervised activity? 7) surgery in the last 6 months? 8) pregnant or gave birth in the last 6 months?',
      pass: 'All answers "no"',
      onFail:
          '2, 3, 6 or 7 = yes, or a heart condition: walking and mobility only until a doctor clears. High blood pressure alone: controlled and under 160/90 → screen S11 (train, capped); not controlled or not known → clearance first. 4: the conditions rule. 5: screen S7. 8: the pregnancy pathway (Adaptations).',
      locks:
          'Everything beyond walking and mobility, only for the answers that need clearance',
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
          'SK-HS1–4, SK-CR, SK-FS, SK-EL, SK-PL, SK-PP, SK-PH, SK-MU (false grip), SK-LS, SK-OP (each per its lock behaviour in the map below)',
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
      locks: 'SK-HS2–4, SK-PH, HSPU',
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
          'SK-BL (skin the cat, German hang, back lever), SK-HF, SK-MU, SK-OC, deep ring dips',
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
          'Ask: any joint pain 3/10+ in the last 6 months, current tendon pain, or a diagnosed injury? Which joint? Bothering you now (0–10)?',
      pass: 'No active pain',
      onFail:
          "Now 3+/10: flag the joint and apply the joint → tag map below; regress related skills 1–2 stages. Past only (0–2 now): run that joint's screen in the placement session. Pain 3+ for 2 weeks → suggest a professional (App Logic 21)",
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
      locks:
          'SK-IH, SK-RL, SK-HS3–4, SK-PH, SK-BL (German hang), free handstand, HSPU',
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
    CalScreen(
      id: 'S11',
      name: 'Blood pressure and breath-holding',
      how:
          'Ask (from the onboarding health screen): high blood pressure (controlled or not), a heart condition, or advice to avoid heavy lifting?',
      pass: 'All "no", or medical clearance',
      onFail:
          'S11 (blood pressure): all work capped at RPE 8, breathing through every rep; no 1–3RM, max-rep or max-hold tests and no push press. Placement uses submaximal tests: stop at RPE 8 (about 2 reps or 5 s in reserve) and count that result. Uncontrolled high blood pressure: medical clearance first (S0).',
      locks:
          'Max-rep and max-hold tests (gates run submaximal), weighted dips and pull-ups above +25% BW',
      retest: 'Every 6 months',
      retestDays: 180,
    ),
    CalScreen(
      id: 'S12',
      name: 'Landing readiness',
      how:
          'Balance on one leg for 30 s each side, then 5 slow step-downs from a low box each leg',
      pass: 'Steady balance, knees track the toes, no pain',
      onFail: 'Landing drill and step-ups only',
      locks: 'Box jumps, broad jumps, jump rope and other plyometric rows',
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
      screens: ['S6', 'S7'],
      behaviour: 'Cap volume if elbow pain; stop at advanced tuck if S6 fails',
    ),
    CalSkillLock(
      skillId: 'SK-FT',
      screens: ['S7'],
      behaviour: 'Cap volume if elbow pain',
    ),
    CalSkillLock(
      skillId: 'SK-BL',
      screens: ['S3', 'S6', 'S7', 'S8'],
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

  static const List<CalJointHold> jointHolds = [
    CalJointHold(
      joint: 'Wrist',
      tagsHeld: 'WR',
      screens: ['S1'],
      also: 'Fists or parallettes for push-ups and supports',
    ),
    CalJointHold(
      joint: 'Elbow',
      tagsHeld: 'EF, SA',
      screens: ['S7'],
      also: 'No weighted pulls; band-assisted levers',
    ),
    CalJointHold(
      joint: 'Shoulder',
      tagsHeld: 'SA, SE, overhead WR',
      screens: ['S2', 'S3'],
      also: 'No dips past 90°; no end-range hangs',
    ),
    CalJointHold(
      joint: 'Knee',
      tagsHeld: 'Power rows; pistols, shrimp and deep squats',
      screens: ['S4', 'S12'],
      also: 'Box squats to a pain-free depth',
    ),
    CalJointHold(
      joint: 'Lower back',
      tagsHeld: 'Hinge rows (Nordics, loaded single-leg RDL)',
      screens: ['S5'],
      also: 'Hinge drill and glute bridges',
    ),
    CalJointHold(
      joint: 'Neck',
      tagsHeld: 'Rolls, HSPU, dragon flag',
      screens: ['S9'],
      also: 'Neutral-neck work only',
    ),
    CalJointHold(
      joint: 'Other',
      tagsHeld: 'No tag map',
      screens: ['S7'],
      also:
          'WAVE asks which movements hurt; physio check suggested before loading them',
    ),
  ];

  static const List<CalExerciseLock> exerciseLocks = [
    CalExerciseLock(
      rows: 'Box jumps, broad jumps, jump rope, pogo hops',
      screens: ['S12'],
      fallback: 'Landing drill and step-ups',
    ),
    CalExerciseLock(
      rows: 'Max-rep and max-hold tests',
      screens: ['S11'],
      fallback: 'Submaximal placement tests at RPE 8 (S11 rule)',
    ),
    CalExerciseLock(
      rows: 'Nordic curls, loaded single-leg RDL',
      screens: ['S5'],
      fallback: 'Hinge drill, glute bridge',
    ),
  ];
}
