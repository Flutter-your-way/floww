import 'package:floww/core/calisthenics/models/cal_reference.dart';

class CalReferenceData {
  CalReferenceData._();

  static const String adaptationsIntro =
      'Coaching guidance, not medical advice. Values marked (heuristic) are starting points to validate with real users.';

  static const List<CalAdaptation> adaptations = [
    CalAdaptation(
      situation:
          'Heavier bodyweight (e.g. BMI ≥30) or very low relative strength',
      risk:
          'Push-ups and pull-ups are relative-strength tests; the rep gates can be unfair and joint load is high',
      adaptation:
          'Start at UB with higher inclines and bands; replace box jumps and landing drills with step-ups and tempo squats; add walking as the first conditioning',
      altGate:
          'Alt pull gate (heuristic): 10 feet-flat inverted rows OR a 5 s negative pull-up counts as the "1 pull-up" Beginner gate. Alt push gate: 10 low-incline push-ups',
      affects: 'Level Gates & Placement; UB-01…UB-04; BG-01 plyometrics',
    ),
    CalAdaptation(
      situation: 'Very light or tall/long-limbed users',
      risk: 'Leverage makes levers and planche harder',
      adaptation:
          'Expect longer timelines; progress by stage; never force the shape',
      altGate: 'Same gates; skill advance rules are stage-based',
      affects: 'Skill Stages; Guides',
    ),
    CalAdaptation(
      situation: 'Age 13–17',
      risk: 'Growth plates, tendons and judgement are still developing',
      adaptation:
          'Supervised, technique-first, no weighted work, no maximal single reps, no human flag, one-arm work or full levers',
      altGate:
          'Keep to UB–BI programs; skills stop at advanced tuck / tuck planche; coach or parent oversight',
      affects: 'Programs; Skill Stages; app age gate',
    ),
    CalAdaptation(
      situation: 'Age 50+',
      risk: 'Slower tendon recovery, joint wear, balance',
      adaptation:
          '+5 min warm-up, longer ramps (Nordics, eccentrics, weighted), replace jumps with step-ups, 2 min rest on hard sets',
      altGate: 'Same gates; allow 12-week blocks instead of 8',
      affects: 'Warm-Ups; Periodization; BG-01/BI-01',
    ),
    CalAdaptation(
      situation: 'Pregnancy / postpartum',
      risk: 'Core pressure, joint laxity, supine and inverted positions',
      adaptation:
          'Medical clearance first. Lower intensity (RPE ≤6–7), no inversion or maximal core flexion, no hollow or dragon-flag work; follow the clinician',
      altGate: 'Do not place by gates; use a clinician-approved plan',
      affects: 'All programs; Screening S0, S8',
    ),
    CalAdaptation(
      situation: 'Return after injury or illness',
      risk: 'Re-injury from jumping back in',
      adaptation:
          'Follow rules 5–6 (≥10 and ≥28 days off), then regress 1–2 stages at 60–70% volume; pain ≥3/10 stops the exercise',
      altGate: 'Retest the gates before resuming the previous level',
      affects: 'App Logic rules 4–6',
    ),
    CalAdaptation(
      situation: 'Hypermobility',
      risk: 'Joints reach end range without muscle control',
      adaptation:
          'Stability work first; no end-range holds; shorter lever holds; lock back lever and German hang',
      altGate: 'Screening S6',
      affects: 'Screening; SK-BL',
    ),
    CalAdaptation(
      situation: 'No pull-up bar',
      risk: 'Pull volume stalls',
      adaptation:
          'Table inverted rows (sturdy table), towel over a door, backpack rows, playground bars; the app marks pull sessions "equipment needed"',
      altGate: 'Placement without a pull-up bar uses the inverted-row alt gate',
      affects: 'Programs; Exercise Library equipment',
    ),
    CalAdaptation(
      situation: 'Left/right asymmetry',
      risk: 'Weaker side lags behind',
      adaptation:
          'Start every single-sided set with the weaker side and match reps on the stronger side',
      altGate: 'Gates use the weaker side',
      affects: 'All unilateral work',
    ),
    CalAdaptation(
      situation:
          'Pain red flags (night pain, numbness, weakness, swelling, pain that worsens)',
      risk: 'Serious injury missed',
      adaptation:
          'Stop the exercise and advise a professional (physio or doctor)',
      altGate: 'n/a',
      affects: 'App Logic rule 4',
    ),
  ];

  static const String conditioningIntro =
      'Optional day in each program (Sessions: "Optional – Zone-2 & Mobility"). Rows reference Exercise Library IDs.';

  static const List<CalAerobicTarget> aerobic = [
    CalAerobicTarget(
      level: 'UB',
      zoneTwo: '1 optional session of 20–30 min; walking counts',
      intervals: 'None',
      notes:
          'General guidance: adults benefit from 150–300 min/week of moderate activity (WHO 2020).',
    ),
    CalAerobicTarget(
      level: 'BG',
      zoneTwo: '1–2 sessions of 20–30 min',
      intervals: 'None',
      notes: 'Jump rope only after landing drills are clean.',
    ),
    CalAerobicTarget(
      level: 'BI',
      zoneTwo: '1–2 sessions of 20–40 min',
      intervals: 'None',
      notes: 'Keep conversational pace so recovery is not hurt.',
    ),
    CalAerobicTarget(
      level: 'IA',
      zoneTwo: '1–2 sessions of 30–40 min',
      intervals: 'Optional 4×4 min once a week, not before skill days',
      notes: 'Skip intervals in a deload-adjacent week.',
    ),
    CalAerobicTarget(
      level: 'AD',
      zoneTwo: '1–2 sessions of 30–40 min',
      intervals: 'Optional 4×4 min once a week',
      notes: 'Zone-2 acts as active recovery; never replaces the rest day.',
    ),
  ];

  static const List<CalMobilityTarget> mobility = [
    CalMobilityTarget(
      need: 'Overhead shoulder flexion (handstand, HSPU)',
      target: 'Arms overhead beside the ears with ribs down',
      test: 'Wall-angel test (S2)',
      drills: 'Wall angels, thoracic extension',
    ),
    CalMobilityTarget(
      need: 'Shoulder extension (back lever, dips, flag)',
      target: 'Hands behind on a chair with shoulder blades down',
      test: 'S3',
      drills: 'Shoulder extension opener, band face pulls',
    ),
    CalMobilityTarget(
      need: 'Hip flexor length (L-sit, pistol, hollow)',
      target: 'Back knee near the wall without arching',
      test: 'Couch stretch',
      drills: 'Couch stretch',
    ),
    CalMobilityTarget(
      need: 'Hamstring and adductor length (L-sit, V-sit, pike, press)',
      target: 'Seated pike with a flat back; straddle with a tall spine',
      test: 'Seated pike',
      drills:
          'Seated pike and straddle stretch (active), pike compression lift',
    ),
    CalMobilityTarget(
      need: 'Ankle dorsiflexion (squat, pistol)',
      target: 'Knee over 2nd toe 10 cm from the wall',
      test: 'Knee-to-wall',
      drills: 'Ankle knee-to-wall mobilization, tibialis raise',
    ),
    CalMobilityTarget(
      need: 'Thoracic extension (overhead, flag)',
      target: 'Ribs close and chest open over a bench',
      test: 'Bench lean',
      drills: 'Thoracic extension over bench or foam roller',
    ),
  ];

  static const String pathwaysIntro =
      'Single source of truth for sequencing. The Level Gates sheet gives the starting level; this sheet says what runs, with what, and what happens if a gate is missed.';

  static const List<CalPathwayStep> pathway = [
    CalPathwayStep(
      step: '1',
      condition: 'Placement says Ultra Beginner',
      run: 'UB-01 (8 weeks)',
      runWith: 'Optional Zone-2 and mobility day',
      layout: '3 full-body days',
      next: 'Retest the 4 Beginner gates in week 8',
    ),
    CalPathwayStep(
      step: '2a',
      condition: 'All 4 Beginner gates pass',
      run: 'BG-01',
      runWith: '—',
      layout: '3 days',
      next: 'Run BG-01',
    ),
    CalPathwayStep(
      step: '2b',
      condition: 'Push-up gate missed',
      run: 'UB-02 (12 weeks)',
      runWith: 'UB-04 stacked on 2 of the 3 days',
      layout:
          '3 days: UB-02 session, then the UB-04 add-on on days 1 and 3 (about 50 min). Order on stacked days: main workout → UB-04 workout → one combined cooldown',
      next: 'Week 12 test: 10 clean push-ups',
    ),
    CalPathwayStep(
      step: '2c',
      condition: 'Pull-up gate missed',
      run: 'UB-03 (12 weeks)',
      runWith: 'UB-04 stacked on 2 of the 3 days',
      layout:
          '3 days: UB-03 session, then the UB-04 add-on on days 1 and 3 (about 55 min). Order on stacked days: main workout → UB-04 workout → one combined cooldown',
      next: 'Week 12 test: 1 strict pull-up',
    ),
    CalPathwayStep(
      step: '2d',
      condition: 'Both push-up and pull-up gates missed',
      run: 'UB-02 first, then UB-03',
      runWith: 'UB-04 on both',
      layout:
          'Do not run UB-02 and UB-03 in the same week; finish one, then the other). Order on stacked days: main workout → UB-04 workout → one combined cooldown',
      next: 'After both: retest all gates',
    ),
    CalPathwayStep(
      step: '2e',
      condition: 'Only squat or plank missed',
      run: 'Repeat UB-01 weeks 3–8 (no UB-04)',
      runWith: 'Optional Zone-2 and mobility day',
      layout:
          '3 days. Do NOT add UB-04: UB-01 already trains squat, hinge and plank, and UB-04 would repeat the same exercises on the same days',
      next: 'Retest in week 8',
    ),
    CalPathwayStep(
      step: '3',
      condition: 'All gates pass after step 2',
      run: 'BG-01',
      runWith: '—',
      layout: '3 days',
      next: '—',
    ),
  ];

  static const List<CalLevelMove> levelMoves = [
    CalLevelMove(
      from: 'BG-01',
      to: 'BI-01',
      gates: 'Start Beg→Int column',
      weeks: '8 weeks',
      ifMissed: 'Repeat weeks 5–8 (Intensify/Peak) at the same loads',
      skillNote: 'Planche protraction and wall handstand only',
    ),
    CalLevelMove(
      from: 'BI-01',
      to: 'IA-01',
      gates: 'Start Int→Adv column',
      weeks: '12 weeks',
      ifMissed: 'Repeat weeks 9–12 and retest',
      skillNote:
          'Planche lean 20 s and wall handstand 30 s are trained in BI-01; unassisted tuck lever only at 8 pull-ups',
    ),
    CalLevelMove(
      from: 'IA-01',
      to: 'AD-01',
      gates: 'Start Advanced column',
      weeks: '12 weeks',
      ifMissed: 'Repeat weeks 9–12 and retest',
      skillNote: 'Needs 1 strict muscle-up and a 25% BW pull-up for 5',
    ),
    CalLevelMove(
      from: 'AD-01',
      to: 'AD-01 (rotate skill priorities)',
      gates: 'No higher level',
      weeks: '12-week blocks',
      ifMissed: 'Rotate primary and secondary skills each block',
      skillNote: 'Respect the weekly caps',
    ),
  ];

  static const List<String> skillChoice = [
    'Pick one primary and one optional secondary skill per block (Skill Templates table D).',
    'Every skill respects its screens (Screening lock map) and the weekly load caps.',
    'Time estimates are heuristics; progression is gate-based and not calendar-based.',
  ];

  static const List<CalPrinciple> principles = [
    CalPrinciple(
      principle: 'Progressive overload (double progression)',
      application:
          'Every row has a rep range + a rule. Hit top of range on all sets → next variation / +load.',
      basis:
          'Core resistance-training principle; Lopez et al. 2021 – load matters less than effort when sets are taken near failure, so harder bodyweight variations work.',
    ),
    CalPrinciple(
      principle: 'Weekly hard-set volume',
      application:
          'Volume Check sheet totals sets/pattern/level and flags ranges that are too low/high.',
      basis:
          'Schoenfeld, Ogborn & Krieger 2017 (dose–response); Baz-Valle et al. 2022.',
    ),
    CalPrinciple(
      principle: 'Frequency ≥ 2×/week per pattern',
      application:
          'Push, pull and legs are each hit ≥2×/week from Level 2 onward.',
      basis: 'Schoenfeld, Ogborn & Krieger 2016 (frequency meta-analysis).',
    ),
    CalPrinciple(
      principle: 'Proximity to failure (RIR / RPE)',
      application:
          'RIR 3–4 for beginners → RIR 1–2 for advanced; heavy skill days use RPE 8–9.',
      basis:
          'Helms et al. 2016 (RPE/RIR scale); Refalo et al. 2022–23 (proximity to failure).',
    ),
    CalPrinciple(
      principle: 'Rest intervals',
      application:
          '90 s beginners; 120–180 s for main strength/skill sets; 45–75 s accessories.',
      basis: 'Schoenfeld et al. 2016 (rest intervals, hypertrophy & strength).',
    ),
    CalPrinciple(
      principle: 'Tempo & control',
      application:
          'Negatives (4–5 s) and paused reps are programmed from Ultra Beginner to Beginner → Intermediate; full range every rep.',
      basis: 'Eccentric training literature; practical coaching.',
    ),
    CalPrinciple(
      principle: 'Tendon & connective-tissue adaptation',
      application:
          'Straight-arm skills enter at Beginner → Intermediate in small doses (planche lean, band-assisted tuck lever); deloads every ~4th week; raise exposure gradually.',
      basis:
          'Bohm, Mersmann & Arampatzis 2015 (tendon adaptation); gymnastics conditioning practice.',
    ),
    CalPrinciple(
      principle: 'Skill practice: fresh & submaximal',
      application:
          'Skill/power rows come early in sessions; dedicated skill days at Intermediate → Advanced and Advanced; stop at form loss.',
      basis: 'Motor-learning principles; gymnastics coaching.',
    ),
    CalPrinciple(
      principle: 'Push : pull balance',
      application:
          'Volume Check compares push and pull; pull ≥ push in all levels except where noted.',
      basis: 'Common physio/strength-coaching practice.',
    ),
    CalPrinciple(
      principle: 'Periodization & deloads',
      application:
          'Periodization sheet: volume multipliers by week, deload weeks, retests at end of block.',
      basis:
          'Practitioner consensus; Bell et al. 2020–2023 (overreaching & deloading reviews).',
    ),
    CalPrinciple(
      principle: 'Progression gates',
      application:
          'Level Gates sheet: objective tests and 80% pass rule with auto-placement.',
      basis: 'Coaching practice.',
    ),
    CalPrinciple(
      principle: 'Leverage-based loading',
      application:
          'Raising hand height removes load: a standard push-up moves roughly two-thirds of bodyweight, inclines far less.',
      basis:
          'Ebben et al. 2011; Suprak et al. 2011 (push-up variations & load)',
    ),
    CalPrinciple(
      principle: 'Frequency 3×/week',
      application:
          'Three short sessions give frequent practice with 48 h recovery between.',
      basis: 'Schoenfeld et al. 2016 (training frequency)',
    ),
    CalPrinciple(
      principle: 'Reps in reserve (RIR)',
      application:
          'Beginners train 3–4 reps from failure; closer as technique stabilises.',
      basis: 'Helms et al. 2016 (RPE/RIR); Lopez et al. 2021',
    ),
    CalPrinciple(
      principle: 'Straight-arm and elbow load caps',
      application:
          'Weekly caps on SA, SE, WR and EF days; 48 h between hard exposures',
      basis:
          'Coaching heuristic; tendons adapt more slowly than muscle (Bohm et al. 2015). Tune with data.',
    ),
    CalPrinciple(
      principle: 'Screening before high-risk skills',
      application:
          'Shoulder extension, wrist, hypermobility and inversion tests gate skill tracks',
      basis: 'Coaching practice; not diagnostic.',
    ),
    CalPrinciple(
      principle: 'Nordic and eccentric ramp',
      application: '1–2 sets first, +1 rep per week',
      basis:
          'Nordic training reduces hamstring injury risk with progressive loading (Petersen 2011; van der Horst 2015). Verify before citing.',
    ),
    CalPrinciple(
      principle: 'Aerobic base',
      application: '1–2 Zone-2 sessions a week, optional',
      basis:
          'WHO 2020 physical-activity guidelines: 150–300 min/week moderate activity.',
    ),
    CalPrinciple(
      principle: 'Seconds in reserve for holds',
      application:
          'RIR on isometrics is converted to stop-before-form-breaks seconds',
      basis: 'Practical conversion; validate.',
    ),
    CalPrinciple(
      principle: 'Relative strength and body size',
      application: 'Alt gates and higher inclines for heavier users',
      basis: 'Heuristic; see Adaptations.',
    ),
    CalPrinciple(
      principle: 'Special populations',
      application: 'Teens, 50+, pregnancy, return from injury',
      basis: 'Guidance only; defer to a clinician.',
    ),
  ];

  static const List<String> safety = [
    'General programming templates, not individual medical advice. Adjust for injury history, hypermobility, age and training background; get cleared by a doctor/physio for medical conditions.',
    'Stop for sharp joint pain, nerve symptoms (numbness/tingling), pain lasting >48 h, or elbow/biceps-tendon pain from lever/flag/planche work: regress and reduce volume.',
    'Inverted positions (inverted hang, handstands, back lever) are not suitable for people with glaucoma, retinal disease or uncontrolled high blood pressure.',
    'Rolls and arm balances: use mats and learn bail-outs; protect the neck.',
    'Straight-arm skills: ≥48 h between hard sessions; enter gradually; never test max holds when fatigued.',
    'Nutrition and sleep: ≈1.6–2.2 g protein/kg/day (Morton et al. 2018), enough calories, 7–9 h sleep.',
  ];

  static const List<CalEngineRule> engineRules = [
    CalEngineRule(
      number: 1,
      condition:
          'All planned sets hit the TOP of the rep/time range with clean form on 2 consecutive sessions',
      action: 'Advance one stage (reset to stage\'s lower range next session)',
      why: 'Double progression; avoids skipping unready tendons',
    ),
    CalEngineRule(
      number: 2,
      condition: 'Hit lower range but not top, form clean',
      action: 'Stay in stage; add reps/seconds next session',
      why: 'Overload via time under tension / reps',
    ),
    CalEngineRule(
      number: 3,
      condition:
          'Form breaks before the minimum reps/time on 2 consecutive sessions',
      action: 'Regress one stage OR reduce sets by 1 for a week',
      why: 'Quality > quantity for skills',
    ),
    CalEngineRule(
      number: 4,
      condition:
          'Pain ≥ 3/10 or sharp/pinching pain in wrist, elbow or shoulder',
      action: 'Stop the exercise; regress 1–2 stages; suggest physio if >48 h',
      why: 'Joint tolerance protects long-term progress',
    ),
    CalEngineRule(
      number: 5,
      condition: 'Missed ≥10 days',
      action: 'Resume at stage −1 with 70% volume for week 1',
      why: 'Detraining of tendon/skill',
    ),
    CalEngineRule(
      number: 6,
      condition: 'Missed ≥28 days',
      action: 'Resume at stage −2 with 60% volume',
      why: 'Larger detraining effect',
    ),
    CalEngineRule(
      number: 7,
      condition:
          'Straight-arm skills (planche, levers, flags): max 3 hard sessions/week with ≥48 h between same skill',
      action: 'Block extra sessions; offer light technique work',
      why: 'Tendon recovery slower than muscle',
    ),
    CalEngineRule(
      number: 8,
      condition: '4 consecutive weeks of training',
      action: 'Schedule a deload week (≈60% sets, same stage)',
      why: 'Deloading supports recovery and connective-tissue adaptation',
    ),
    CalEngineRule(
      number: 9,
      condition:
          'Session fatigue high (RPE ≥ 9 on warm-up sets, or user reports \'dead\')',
      action: 'Skip max-effort skills; do technique only',
      why: 'Skill quality drops under fatigue',
    ),
    CalEngineRule(
      number: 10,
      condition: 'Stage mastery reached',
      action:
          'Shift to maintenance (1 session/week) and unlock next skill track',
      why: 'Free recovery bandwidth for new skills',
    ),
    CalEngineRule(
      number: 11,
      condition:
          'User completes a Week-12 test (or program exit test) and clears the next gates',
      action: 'Offer the next level\'s placement test and unlock its catalogue',
      why: 'Gated progression: standards not calendar',
    ),
    CalEngineRule(
      number: 12,
      condition: 'User enters Level Gates results',
      action:
          'Recommend starting program via \'Level Gates & Placement\' formula; allow manual override one level down only',
      why: 'Prevents starting too hard',
    ),
    CalEngineRule(
      number: 13,
      condition: 'Gate not cleared',
      action:
          'If a gate is missed at program end, repeat the last 4 weeks (Intensify/Peak) before moving on.',
      why: 'Gates are standards, not dates.',
    ),
    CalEngineRule(
      number: 14,
      condition: 'Screening locks',
      action:
          'Failed screens lock skills per the Screening lock map; show a regress/prep alternative.',
      why: 'A rep gate never overrides a screen.',
    ),
    CalEngineRule(
      number: 15,
      condition: 'Load-tag caps',
      action:
          'Before scheduling, count days per tag (SA, SE, WR, EF). If a cap is exceeded, swap the extra skill slot for an untagged skill.',
      why:
          'Caps live in Skill Templates table B; Weekly Calendar verifies them.',
    ),
    CalEngineRule(
      number: 16,
      condition: 'Skill slots',
      action:
          'The user primary/secondary skill fills eligible slots at their current stage; otherwise the default row in Sessions is used.',
      why: 'Primary 2 slots/week, secondary 1; rotate every 6 weeks.',
    ),
    CalEngineRule(
      number: 17,
      condition: 'Time-based sets',
      action:
          'For holds, "RIR" means seconds in reserve: RIR 4 ≈ stop 8–10 s before form breaks.',
      why: 'Already converted in Sessions effort text.',
    ),
    CalEngineRule(
      number: 18,
      condition: 'First-exposure ramp',
      action:
          'Nordic curls, eccentrics and weighted work start at 1–2 sets and 60–70% volume; add 1 rep per week.',
      why: 'Expect DOMS in week 1.',
    ),
    CalEngineRule(
      number: 19,
      condition: 'Weighted start load',
      action:
          'Start +5% BW if entering with 8–10 pull-ups, +10% if 12+. Add 2.5 kg when all sets hit the top of the range at RPE ≤8; drop 10% after two stalled weeks.',
      why: 'The +10–20% and +40–60% BW ranges are destinations.',
    ),
    CalEngineRule(
      number: 20,
      condition: 'Plyometrics',
      action:
          'Landing drill competence before box jumps; skip jumps for knee pain, BMI ≥30 or age 50+ and use step-ups.',
      why: 'See Adaptations.',
    ),
    CalEngineRule(
      number: 21,
      condition: 'Pain scale',
      action:
          '0–2/10 continue; 3–4 reduce load or regress one stage; ≥5, sharp, night pain, numbness or weakness: stop and suggest a professional.',
      why: 'Extends rule 4.',
    ),
    CalEngineRule(
      number: 22,
      condition: 'Push:pull balance',
      action: 'Warn if weekly pull sets fall below push sets.',
      why: 'Volume Check balance block.',
    ),
    CalEngineRule(
      number: 23,
      condition: 'Session time budget',
      action:
          'If the estimated minutes exceed the budget, drop accessory and core sets first; never drop Prehab rows.',
      why: 'Est. min = Sessions col R.',
    ),
    CalEngineRule(
      number: 24,
      condition: 'Optional day',
      action:
          'Zone-2 and mobility are optional; AD users never replace the rest day with intervals.',
      why: 'Conditioning & Mobility.',
    ),
    CalEngineRule(
      number: 25,
      condition: 'Alt gates',
      action:
          'Placement may use the alternative gates in Adaptations (inverted rows, negatives, incline push-ups).',
      why: 'Heuristic; validate with users.',
    ),
    CalEngineRule(
      number: 26,
      condition: 'IDs are immutable',
      action:
          'Exercise and Skill IDs are never reused; renames are allowed. Names in Sessions must match the library (QA check).',
      why: 'Keeps history and swaps safe.',
    ),
    CalEngineRule(
      number: 27,
      condition: 'Pathways',
      action:
          'Use the Pathways sheet to choose UB-01/02/03/04 and level moves.',
      why: 'UB-02 and UB-03 never run in the same week.',
    ),
  ];

  static const List<CalLevelCatalogue> catalogues = [
    CalLevelCatalogue(
      level: 'UB',
      title: 'CALISTHENICS › ULTRA BEGINNER',
      intro:
          'Start here if you can\'t hold a plank, have no pull-up, or are returning after a long break. Build shoulders, hips and habits.',
      gatesLine:
          'Gates to Beginner: 10 push-ups · 1 strict pull-up · 20 squats · 30 s plank',
      programIds: ['UB-01', 'UB-02', 'UB-03', 'UB-04'],
      exerciseIds: [
        'EX-0012',
        'EX-0013',
        'EX-0014',
        'EX-0015',
        'EX-0016',
        'EX-0017',
        'EX-0018',
        'EX-0019',
        'EX-0020',
        'EX-0021',
        'EX-0022',
        'EX-0025',
        'EX-0029',
        'EX-0036',
        'EX-0041',
        'EX-0042',
        'EX-0045',
        'EX-0046',
        'EX-0047',
        'EX-0048',
        'EX-0049',
        'EX-0053',
        'EX-0054',
        'EX-0055',
        'EX-0056',
        'EX-0058',
        'EX-0060',
        'EX-0061',
        'EX-0062',
        'EX-0063',
        'EX-0066',
        'EX-0067',
        'EX-0068',
        'EX-0069',
        'EX-0070',
        'EX-0075',
        'EX-0076',
        'EX-0085',
        'EX-0089',
        'EX-0098',
        'EX-0102',
        'EX-0106',
        'EX-0111',
        'EX-0112',
        'EX-0115',
        'EX-0116',
        'EX-0118',
        'EX-0120',
        'EX-0121',
        'EX-0122',
        'EX-0123',
        'EX-0125',
        'EX-0126',
        'EX-0128',
        'EX-0131',
        'EX-0132',
        'EX-0240',
        'EX-0241',
        'EX-0242',
        'EX-0243',
        'EX-0244',
        'EX-0245',
        'EX-0246',
        'EX-0254',
        'EX-0264',
        'EX-0206',
        'EX-0239',
        'EX-0162',
        'EX-0139',
        'EX-0301',
        'EX-0295',
        'EX-0296',
        'EX-0297',
        'EX-0299',
        'EX-0249',
        'EX-0250',
        'EX-0248',
        'EX-0252',
        'EX-0253',
        'EX-0251',
        'EX-0247',
      ],
    ),
    CalLevelCatalogue(
      level: 'BG',
      title: 'CALISTHENICS › BEGINNER',
      intro:
          'Turn first reps into real strength: strict push-ups, pull-ups, split squats, assisted dips.',
      gatesLine:
          'Gates to Beg → Int: 15 push-ups · 5 pull-ups · 3 dips · 30 squats · 60 s plank · 20 s hollow',
      programIds: ['BG-01'],
      exerciseIds: [
        'EX-0003',
        'EX-0027',
        'EX-0028',
        'EX-0035',
        'EX-0044',
        'EX-0056',
        'EX-0064',
        'EX-0072',
        'EX-0074',
        'EX-0084',
        'EX-0092',
        'EX-0097',
        'EX-0101',
        'EX-0105',
        'EX-0118',
        'EX-0121',
        'EX-0127',
        'EX-0239',
        'EX-0189',
        'EX-0254',
        'EX-0272',
        'EX-0255',
        'EX-0090',
        'EX-0267',
        'EX-0136',
        'EX-0301',
        'EX-0295',
        'EX-0297',
        'EX-0298',
        'EX-0299',
        'EX-0115',
        'EX-0281',
      ],
    ),
    CalLevelCatalogue(
      level: 'BI',
      title: 'CALISTHENICS › BEGINNER → INTERMEDIATE',
      intro:
          'Upper/Lower structure with first skills: tuck lever, L-sit, pistol progressions.',
      gatesLine:
          'Gates to Int → Adv: 25 push-ups · 15 dips · 8 pull-ups · 40 squats · 90 s plank · 1 pistol · skills',
      programIds: ['BI-01'],
      exerciseIds: [
        'EX-0004',
        'EX-0009',
        'EX-0011',
        'EX-0026',
        'EX-0035',
        'EX-0043',
        'EX-0052',
        'EX-0057',
        'EX-0065',
        'EX-0073',
        'EX-0086',
        'EX-0090',
        'EX-0093',
        'EX-0096',
        'EX-0099',
        'EX-0104',
        'EX-0109',
        'EX-0110',
        'EX-0118',
        'EX-0119',
        'EX-0121',
        'EX-0127',
        'EX-0168',
        'EX-0184',
        'EX-0239',
        'EX-0220',
        'EX-0254',
        'EX-0268',
        'EX-0260',
        'EX-0275',
        'EX-0255',
        'EX-0269',
        'EX-0190',
        'EX-0301',
        'EX-0295',
        'EX-0297',
        'EX-0298',
        'EX-0300',
        'EX-0115',
        'EX-0282',
      ],
    ),
    CalLevelCatalogue(
      level: 'IA',
      title: 'CALISTHENICS › INTERMEDIATE → ADVANCED',
      intro:
          'Weighted strength, muscle-up, HSPU and the first advanced lever/planche work.',
      gatesLine:
          'Gates to Advanced: 40 push-ups · 20 dips · 15 pull-ups · +25% BW weighted pull-up · 5 pistols · adv tuck lever 8 s · 1 muscle-up',
      programIds: ['IA-01'],
      exerciseIds: [
        'EX-0001',
        'EX-0006',
        'EX-0007',
        'EX-0010',
        'EX-0024',
        'EX-0033',
        'EX-0038',
        'EX-0040',
        'EX-0050',
        'EX-0077',
        'EX-0079',
        'EX-0081',
        'EX-0082',
        'EX-0087',
        'EX-0091',
        'EX-0094',
        'EX-0100',
        'EX-0103',
        'EX-0114',
        'EX-0124',
        'EX-0129',
        'EX-0159',
        'EX-0166',
        'EX-0171',
        'EX-0185',
        'EX-0198',
        'EX-0222',
        'EX-0228',
        'EX-0237',
        'EX-0239',
        'EX-0258',
        'EX-0254',
        'EX-0268',
        'EX-0260',
        'EX-0277',
        'EX-0278',
        'EX-0301',
        'EX-0297',
        'EX-0298',
        'EX-0300',
        'EX-0296',
        'EX-0027',
        'EX-0156',
        'EX-0276',
      ],
    ),
    CalLevelCatalogue(
      level: 'AD',
      title: 'CALISTHENICS › ADVANCED',
      intro:
          'Heavy weighted work and elite skills in 12-week waves. Rotate priorities each block.',
      gatesLine: '',
      programIds: ['AD-01'],
      exerciseIds: [
        'EX-0002',
        'EX-0005',
        'EX-0008',
        'EX-0023',
        'EX-0030',
        'EX-0031',
        'EX-0032',
        'EX-0034',
        'EX-0037',
        'EX-0039',
        'EX-0051',
        'EX-0059',
        'EX-0071',
        'EX-0078',
        'EX-0080',
        'EX-0083',
        'EX-0088',
        'EX-0095',
        'EX-0107',
        'EX-0108',
        'EX-0113',
        'EX-0117',
        'EX-0130',
        'EX-0152',
        'EX-0167',
        'EX-0169',
        'EX-0172',
        'EX-0173',
        'EX-0192',
        'EX-0209',
        'EX-0221',
        'EX-0238',
        'EX-0239',
        'EX-0254',
        'EX-0258',
        'EX-0255',
        'EX-0301',
        'EX-0297',
        'EX-0298',
        'EX-0300',
        'EX-0296',
        'EX-0284',
      ],
    ),
  ];
}
