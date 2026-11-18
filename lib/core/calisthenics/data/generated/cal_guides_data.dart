import 'package:floww/core/calisthenics/models/cal_guide.dart';
import 'package:floww/core/calisthenics/models/cal_reference.dart';

class CalGuidesData {
  CalGuidesData._();

  static const List<CalGuide> all = [
    CalGuide(
      skillId: 'SK-FL',
      title: 'GUIDE › FRONT LEVER',
      intro:
          'Tier 8/10 · BG → AD · Lats, core and scapular depression strength. Typical time to full lever: 6–18 months of consistent training.',
      overview: [
        CalTextPair(
          'What it is',
          'A horizontal, face-up hold from a bar or rings with arms straight and body in one line. Trains lats, teres major, lower traps, abs, biceps (isometric) and forearms.',
        ),
        CalTextPair(
          'Equipment',
          'Pull-up bar (preferred for learning) or gymnastic rings; mat; resistance band for assisted holds.',
        ),
        CalTextPair(
          'Frequency',
          'Skill holds 3×/week with ≥48 h between hard sessions. Strength support 2×/week.',
        ),
        CalTextPair(
          'Level range',
          'Beginner (hollow, scapular work) → Advanced (straddle / full lever).',
        ),
      ],
      readiness: [
        CalReadinessItem(
          name: 'Strict pull-ups',
          unit: 'reps',
          minimum: 8.0,
          why: 'Base pulling strength',
        ),
        CalReadinessItem(
          name: 'Active dead hang',
          unit: 's',
          minimum: 40.0,
          why: 'Scapular depression endurance',
        ),
        CalReadinessItem(
          name: 'Hollow body hold',
          unit: 's',
          minimum: 30.0,
          why: 'Body-line tension',
        ),
        CalReadinessItem(
          name: 'Scapular pull-ups',
          unit: 'reps',
          minimum: 10.0,
          why: 'Straight-arm depression strength',
        ),
        CalReadinessItem(
          name: 'Strict hanging knee raises',
          unit: 'reps',
          minimum: 10.0,
          why: 'Hip-flexor / core control',
        ),
      ],
      readinessNote:
          'In the programs: BI-01 uses stage 3, the band-assisted tuck (EX-0275), from 5 strict pull-ups. The readiness check above is for the UNASSISTED tuck (stage 4): 8 strict pull-ups and a 30 s hollow hold.',
      ladder: [
        CalGuideStage(
          name: 'EX-0177 · Hollow body hold + active hang',
          stage: 1,
          level: 'BG',
          prescription: '3 × 20–40 s',
          rest: 45,
          weeks: '2–4',
          advanceWhen: '3×40 s hollow, 3×40 s active hang',
          cues: 'Cues: Ribs down, lats active\nErrors: Arching',
        ),
        CalGuideStage(
          name: 'EX-0179 · Scapular pull-ups / depression',
          stage: 2,
          level: 'BG',
          prescription: '3 × 8–10 reps',
          rest: 60,
          weeks: '2–4',
          advanceWhen: '3×10 clean',
          cues:
              'Cues: Arms straight; pull shoulders down\nErrors: Bending elbows',
        ),
        CalGuideStage(
          name: 'EX-0275 · Band-assisted tuck front lever hold',
          stage: 3,
          level: 'BI',
          prescription: '4 × 8–12 s',
          rest: 90,
          weeks: '2–6',
          advanceWhen: '4×12 s; unassisted at 8 pull-ups + 30 s hollow',
          cues:
              'Cues: band around hips, shoulders down\nErrors: bent arms; shrugging',
        ),
        CalGuideStage(
          name: 'EX-0184 · Tuck front lever hold',
          stage: 4,
          level: 'BI',
          prescription: '5 × 8–12 s',
          rest: 90,
          weeks: '3–8',
          advanceWhen: '5×12 s',
          cues:
              'Cues: Hips level with shoulders, back rounded\nErrors: Hips dropping',
        ),
        CalGuideStage(
          name: 'EX-0170 · Advanced tuck front lever',
          stage: 5,
          level: 'IA',
          prescription: '5 × 6–10 s',
          rest: 90,
          weeks: '6–16',
          advanceWhen: '5×10 s',
          cues:
              'Cues: Open hips slightly, back flat\nErrors: Bent arms; hips below shoulders',
        ),
        CalGuideStage(
          name: 'EX-0178 · One-leg front lever',
          stage: 6,
          level: 'IA',
          prescription: '5 × 4–8 s/side',
          rest: 120,
          weeks: '6–12',
          advanceWhen: '5×8 s/side',
          cues: 'Cues: Alternate legs\nErrors: Piking',
        ),
        CalGuideStage(
          name: 'EX-0180 · Straddle front lever',
          stage: 7,
          level: 'AD',
          prescription: '5 × 4–8 s',
          rest: 120,
          weeks: '8–20',
          advanceWhen: '5×8 s',
          cues: 'Cues: Straddle wide, lats engaged\nErrors: Hips sag',
        ),
        CalGuideStage(
          name: 'EX-0174 · Full front lever',
          stage: 8,
          level: 'AD',
          prescription: '5 × 3–6 s',
          rest: 120,
          weeks: '8–24',
          advanceWhen: '5×6 s (mastery)',
          cues: 'Cues: Whole body rigid\nErrors: Rounded shoulders',
        ),
      ],
      ladderNote:
          'Typical weeks are estimates for consistent 3×/week training; plateaus of 2–3× longer are normal. Move up only when the \'Advance when\' standard is met twice in a row.',
      microcycle: [
        CalGuideSession(
          title: 'SESSION A · Skill holds & raises (Mon)',
          items: [
            CalGuideItem(
              name: 'Current-stage front lever hold',
              prescription: '5 × 6–12 s',
              note: 'Fresh, straight arms, hips level with shoulders',
              rest: 90,
            ),
            CalGuideItem(
              name: 'Front lever raise (tuck / adv tuck)',
              prescription: '4 × 3–5 reps',
              note: '5 s lowering; stop when hips drop',
              rest: 120,
            ),
            CalGuideItem(
              name: 'Front lever row (tuck / adv tuck)',
              prescription: '3 × 6–8 reps',
              note: 'Keep hips high; pull to lower ribs',
              rest: 120,
            ),
            CalGuideItem(
              name: 'Hollow body hold',
              prescription: '3 × 30–40 s',
              note: 'Ribs down, lower back flat',
              rest: 60,
            ),
          ],
        ),
        CalGuideSession(
          title: 'SESSION B · Support strength (Wed)',
          items: [
            CalGuideItem(
              name: 'Weighted pull-up or strict pull-up',
              prescription: '4 × 4–6 reps',
              note: 'RIR 1–2; dead-hang start',
              rest: 150,
            ),
            CalGuideItem(
              name: 'Inverted row, feet elevated',
              prescription: '3 × 8–10 reps',
              note: 'Body straight; pause 1 s',
              rest: 90,
            ),
            CalGuideItem(
              name: 'Dragon flag negative / hanging L-sit raise',
              prescription: '3 × 5–8 reps',
              note: 'Control the lowering 4–5 s',
              rest: 90,
            ),
            CalGuideItem(
              name: 'Ring biceps curl',
              prescription: '2 × 10–12 reps',
              note: 'Elbow-tendon conditioning',
              rest: 60,
            ),
            CalGuideItem(
              name: 'Band pull-apart',
              prescription: '2 × 15 reps',
              note: 'Shoulder health',
              rest: 45,
            ),
          ],
        ),
        CalGuideSession(
          title: 'SESSION C · Hold volume (Fri)',
          items: [
            CalGuideItem(
              name: 'Current-stage front lever hold (crisp, short)',
              prescription: '6 × 4–8 s',
              note: 'Stop each hold at first sign of hip drop',
              rest: 75,
            ),
            CalGuideItem(
              name: 'Front lever negative (lower from inverted hang)',
              prescription: '3 × 3–5 reps',
              note: '5 s lowering; arms straight',
              rest: 120,
            ),
            CalGuideItem(
              name: 'Hollow body rocks',
              prescription: '3 × 15–20 reps',
              note: 'Stay rigid',
              rest: 45,
            ),
            CalGuideItem(
              name: 'Hanging L-sit raise',
              prescription: '3 × 6–10 reps',
              note: 'Straight legs',
              rest: 75,
            ),
          ],
        ),
      ],
      wave: [
        CalGuideWeek(
          label: 'Week 1 · Accumulate',
          sets: 4,
          seconds: 6,
          effort: 'RIR 3',
          note: 'Learn the line; keep holds short.',
        ),
        CalGuideWeek(
          label: 'Week 2 · Accumulate',
          sets: 5,
          seconds: 6,
          effort: 'RIR 3',
          note: 'Add a set.',
        ),
        CalGuideWeek(
          label: 'Week 3 · Accumulate',
          sets: 5,
          seconds: 8,
          effort: 'RIR 2–3',
          note: 'Add seconds.',
        ),
        CalGuideWeek(
          label: 'Week 4 · Deload',
          sets: 3,
          seconds: 6,
          effort: 'RIR 4',
          note: 'Fewer sets, same stage.',
        ),
        CalGuideWeek(
          label: 'Week 5 · Intensify',
          sets: 5,
          seconds: 8,
          effort: 'RIR 2',
          note: 'Slightly harder lever angle if form clean.',
        ),
        CalGuideWeek(
          label: 'Week 6 · Intensify',
          sets: 5,
          seconds: 10,
          effort: 'RIR 2',
          note: '',
        ),
        CalGuideWeek(
          label: 'Week 7 · Intensify',
          sets: 6,
          seconds: 10,
          effort: 'RIR 1–2',
          note: 'Highest volume week.',
        ),
        CalGuideWeek(
          label: 'Week 8 · Deload',
          sets: 3,
          seconds: 8,
          effort: 'RIR 4',
          note: '',
        ),
        CalGuideWeek(
          label: 'Week 9 · Peak',
          sets: 5,
          seconds: 10,
          effort: 'RIR 2',
          note: 'Quality holds, no failure.',
        ),
        CalGuideWeek(
          label: 'Week 10 · Peak',
          sets: 5,
          seconds: 12,
          effort: 'RIR 1–2',
          note: '',
        ),
        CalGuideWeek(
          label: 'Week 11 · Peak',
          sets: 4,
          seconds: 12,
          effort: 'RIR 1',
          note: 'Aim for a PR hold.',
        ),
        CalGuideWeek(
          label: 'Week 12 · Deload + Test',
          sets: 3,
          seconds: 10,
          effort: 'RIR 4',
          note: 'Test best clean hold; decide to advance.',
        ),
      ],
      waveNote:
          'If you cannot reach the minimum seconds with clean form for 2 sessions, drop one stage for a week. Hold seconds are targets for the stage you are in.',
      support: [
        CalGuideRow(
          'Weighted pull-ups',
          '4×4–6, +5–20% BW',
          'Builds the pulling strength the lever depends on',
        ),
        CalGuideRow(
          'Ring/bar rows, feet elevated',
          '3×8–10',
          'Horizontal pulling for lever angles',
        ),
        CalGuideRow(
          'Scapular pull-ups / depression hangs',
          '3×8–10',
          'Teaches shoulders-down position',
        ),
        CalGuideRow('Dragon flag negatives', '3×5', 'Trunk rigidity'),
        CalGuideRow(
          'Lat hang stretch + thoracic extension',
          '2×30 s',
          'Shoulder flexion range for the lever line',
        ),
        CalGuideRow(
          'Wrist/forearm conditioning',
          '2×15',
          'Grip and forearm tolerance',
        ),
      ],
      troubleshooting: [
        CalGuideRow(
          'Hips drop below shoulders',
          'Weak lats / depression, or fatigued',
          'Return to previous stage; add raises and rows; shorten holds.',
        ),
        CalGuideRow(
          'Elbows bend',
          'Biceps/lats fatigue; holds too long',
          'End the set at the first bend; cue \'straight arms like hooks\'; band assist.',
        ),
        CalGuideRow(
          'Can\'t get into position',
          'Weak depression or tight lats',
          'Raise from inverted hang; use band-assisted tuck holds.',
        ),
        CalGuideRow(
          'Elbow/tendon ache after sessions',
          'Too much straight-arm volume',
          'Cut hold volume 30–40% for 1–2 weeks; add eccentrics; see a physio if >2 weeks.',
        ),
        CalGuideRow(
          'Plateau >6 weeks',
          'Strength or recovery limit',
          'Add weighted pull-ups; check sleep and food; keep holds to 3×/week.',
        ),
        CalGuideRow(
          'Neck strain',
          'Head cranked',
          'Neutral neck; gaze along the body line.',
        ),
      ],
      safety: [
        'General programming, not medical advice. Get clearance for shoulder, elbow or wrist conditions.',
        'Stop for sharp pain, tingling or numbness. Elbow-tendon pain: regress and reduce volume.',
        'No max holds when fatigued or after hard pulling. Keep a mat under you when practising raises.',
      ],
      faq: [
        CalTextPair(
          'How often can I train it?',
          '3 hold sessions a week with ≥48 h between hard sessions; extra days are support strength only.',
        ),
        CalTextPair(
          'Bar or rings?',
          'Start on a bar (stable). Rings add instability and shoulder demand, so move there later.',
        ),
        CalTextPair(
          'Do I need weighted pull-ups?',
          'Not required early, but +10–20% BW for 5 reps correlates with a strong straddle/full lever.',
        ),
        CalTextPair(
          'How do I know I can advance?',
          'Hit the \'Advance when\' standard on two consecutive sessions with clean form.',
        ),
        CalTextPair(
          'Can I train planche on the same day?',
          'Better on separate days or after levers; limit to 2 straight-arm skills per day.',
        ),
      ],
    ),
    CalGuide(
      skillId: 'SK-BL',
      title: 'GUIDE › BACK LEVER',
      intro:
          'Tier 6/10 · BI → AD · Shoulder-extension strength and control. Typical time to full lever: 3–9 months of consistent training.',
      overview: [
        CalTextPair(
          'What it is',
          'A horizontal, face-down hold from a bar or rings with arms straight behind the body. Trains lats, rear delts, biceps (isometric), glutes and trunk, and requires shoulder-extension range.',
        ),
        CalTextPair(
          'Equipment',
          'Pull-up bar or gymnastic rings; mat; resistance band for assisted German hang.',
        ),
        CalTextPair(
          'Frequency',
          'Skill holds 3×/week with ≥48 h between hard sessions; mobility and support strength on non-hold days.',
        ),
        CalTextPair(
          'Level range',
          'Beginner → Intermediate (skin the cat, German hang) → Advanced (straddle / full lever).',
        ),
      ],
      readiness: [
        CalReadinessItem(
          name: 'Strict pull-ups',
          unit: 'reps',
          minimum: 5.0,
          why: 'Base pulling strength',
        ),
        CalReadinessItem(
          name: 'Active dead hang',
          unit: 's',
          minimum: 40.0,
          why: 'Grip and scapular control',
        ),
        CalReadinessItem(
          name: 'Skin the cat (slow, tucked)',
          unit: 'reps',
          minimum: 5.0,
          why: 'Control through the shoulder-extension range',
        ),
        CalReadinessItem(
          name: 'German hang (tuck, assisted)',
          unit: 's',
          minimum: 15.0,
          why: 'Comfortable end-range exposure',
        ),
        CalReadinessItem(
          name: 'Hollow-to-arch hold',
          unit: 's',
          minimum: 20.0,
          why: 'Body-line control',
        ),
      ],
      readinessNote:
          'Screening comes first: pass S3 (shoulder extension), S6 (hypermobility score under 5 of 9) and S7 (no active shoulder or biceps-tendon pain) on the Screening sheet. A failed screen locks stages 2+ even if this readiness check passes.',
      ladder: [
        CalGuideStage(
          name: 'EX-0156 · Skin the cat (tuck, slow)',
          stage: 1,
          level: 'BI',
          prescription: '3 × 3–5 reps',
          rest: 90,
          weeks: '3–6',
          advanceWhen: '3×5 at 5 s each',
          cues:
              'Cues: Arms straight, tight tuck, stay in comfortable range\nErrors: Dropping into shoulder end-range; bent elbows',
        ),
        CalGuideStage(
          name: 'EX-0154 · German hang (tuck, feet on floor / band assisted)',
          stage: 2,
          level: 'BI',
          prescription: '3 × 8–15 s',
          rest: 90,
          weeks: '3–6',
          advanceWhen: '3×15 s comfortable',
          cues:
              'Cues: Open chest gradually\nErrors: Pain at front of shoulder. Regress: shorter holds',
        ),
        CalGuideStage(
          name: 'EX-0158 · Tuck back lever hold',
          stage: 3,
          level: 'BI',
          prescription: '5 × 5–10 s',
          rest: 90,
          weeks: '4–8',
          advanceWhen: '5×10 s',
          cues: 'Cues: Hips level, shoulders retracted\nErrors: Hips dropping',
        ),
        CalGuideStage(
          name: 'EX-0151 · Advanced tuck back lever',
          stage: 4,
          level: 'IA',
          prescription: '5 × 5–8 s',
          rest: 90,
          weeks: '6–12',
          advanceWhen: '5×8 s',
          cues: 'Cues: Open hip angle slowly\nErrors: Bent arms',
        ),
        CalGuideStage(
          name: 'EX-0155 · One-leg back lever',
          stage: 5,
          level: 'IA',
          prescription: '5 × 4–6 s/side',
          rest: 120,
          weeks: '6–12',
          advanceWhen: '5×6 s/side',
          cues: 'Cues: Alternate extended leg\nErrors: Twisting',
        ),
        CalGuideStage(
          name: 'EX-0157 · Straddle back lever',
          stage: 6,
          level: 'AD',
          prescription: '5 × 4–6 s',
          rest: 120,
          weeks: '8–16',
          advanceWhen: '5×6 s',
          cues: 'Cues: Wide straddle, flat body\nErrors: Arch/head cranked',
        ),
        CalGuideStage(
          name: 'EX-0153 · Full back lever',
          stage: 7,
          level: 'AD',
          prescription: '5 × 3–6 s',
          rest: 120,
          weeks: '8–20',
          advanceWhen: '5×6 s (mastery)',
          cues:
              'Cues: Squeeze glutes, rigid line\nErrors: Shoulder pain: stop & regress',
        ),
      ],
      ladderNote:
          'Typical weeks are estimates for consistent 3×/week training; plateaus of 2–3× longer are normal. Move up only when the \'Advance when\' standard is met twice in a row.',
      microcycle: [
        CalGuideSession(
          title: 'SESSION A · Entry skills & holds (Mon)',
          items: [
            CalGuideItem(
              name: 'Skin the cat (tuck, slow)',
              prescription: '3 × 3–5 reps',
              note: '5 s per rep; stop before shoulder strain',
              rest: 90,
            ),
            CalGuideItem(
              name: 'German hang (supported)',
              prescription: '3 × 10–15 s',
              note: 'Feet on floor or band; breathe',
              rest: 90,
            ),
            CalGuideItem(
              name: 'Current-stage back lever hold',
              prescription: '5 × 5–10 s',
              note: 'Hips level, shoulders retracted',
              rest: 90,
            ),
            CalGuideItem(
              name: 'Back lever negative (from skin the cat)',
              prescription: '3 × 3–4 reps',
              note: 'Control lowering to hold',
              rest: 120,
            ),
          ],
        ),
        CalGuideSession(
          title: 'SESSION B · Support strength (Wed)',
          items: [
            CalGuideItem(
              name: 'Pull-up or chin-up',
              prescription: '4 × 5–8 reps',
              note: 'Dead-hang start',
              rest: 120,
            ),
            CalGuideItem(
              name: 'Inverted row, feet elevated',
              prescription: '3 × 8–10 reps',
              note: 'Pull to lower ribs',
              rest: 90,
            ),
            CalGuideItem(
              name: 'Reverse plank hold',
              prescription: '3 × 20–30 s',
              note: 'Shoulder-extension strength',
              rest: 60,
            ),
            CalGuideItem(
              name: 'Superman hold',
              prescription: '3 × 20–30 s',
              note: 'Glute/back extension',
              rest: 45,
            ),
            CalGuideItem(
              name: 'Ring biceps curl',
              prescription: '2 × 10–12 reps',
              note: 'Biceps-tendon conditioning',
              rest: 60,
            ),
          ],
        ),
        CalGuideSession(
          title: 'SESSION C · Hold volume (Fri)',
          items: [
            CalGuideItem(
              name: 'Current-stage back lever hold (short)',
              prescription: '5 × 4–8 s',
              note: 'Stop at the first hip drop',
              rest: 75,
            ),
            CalGuideItem(
              name: 'Hollow-arch rocks',
              prescription: '3 × 10–12 reps',
              note: 'Smooth transition',
              rest: 45,
            ),
            CalGuideItem(
              name: 'Skin the cat to German hang (slow)',
              prescription: '3 × 3–4 reps',
              note: 'Gradual range',
              rest: 90,
            ),
          ],
        ),
      ],
      wave: [
        CalGuideWeek(
          label: 'Week 1 · Accumulate',
          sets: 4,
          seconds: 5,
          effort: 'RIR 3',
          note: 'Own the entry; short holds.',
        ),
        CalGuideWeek(
          label: 'Week 2 · Accumulate',
          sets: 4,
          seconds: 6,
          effort: 'RIR 3',
          note: '',
        ),
        CalGuideWeek(
          label: 'Week 3 · Accumulate',
          sets: 5,
          seconds: 6,
          effort: 'RIR 2–3',
          note: 'Add a set.',
        ),
        CalGuideWeek(
          label: 'Week 4 · Deload',
          sets: 3,
          seconds: 5,
          effort: 'RIR 4',
          note: '',
        ),
        CalGuideWeek(
          label: 'Week 5 · Intensify',
          sets: 5,
          seconds: 6,
          effort: 'RIR 2',
          note: '',
        ),
        CalGuideWeek(
          label: 'Week 6 · Intensify',
          sets: 5,
          seconds: 8,
          effort: 'RIR 2',
          note: 'Add seconds.',
        ),
        CalGuideWeek(
          label: 'Week 7 · Intensify',
          sets: 5,
          seconds: 8,
          effort: 'RIR 1–2',
          note: 'Highest volume.',
        ),
        CalGuideWeek(
          label: 'Week 8 · Deload',
          sets: 3,
          seconds: 6,
          effort: 'RIR 4',
          note: '',
        ),
        CalGuideWeek(
          label: 'Week 9 · Peak',
          sets: 5,
          seconds: 8,
          effort: 'RIR 2',
          note: '',
        ),
        CalGuideWeek(
          label: 'Week 10 · Peak',
          sets: 5,
          seconds: 10,
          effort: 'RIR 1–2',
          note: '',
        ),
        CalGuideWeek(
          label: 'Week 11 · Peak',
          sets: 4,
          seconds: 10,
          effort: 'RIR 1',
          note: 'PR hold.',
        ),
        CalGuideWeek(
          label: 'Week 12 · Deload + Test',
          sets: 3,
          seconds: 8,
          effort: 'RIR 4',
          note: 'Test best clean hold; decide to advance.',
        ),
      ],
      waveNote:
          'If you cannot reach the minimum seconds with clean form for 2 sessions, drop one stage for a week. Hold seconds are targets for the stage you are in.',
      support: [
        CalGuideRow(
          'Skin the cat (progressively slower)',
          '3×3–5',
          'Builds shoulder-extension control',
        ),
        CalGuideRow(
          'Supported German hang',
          '3×10–15 s',
          'Shoulder-extension range',
        ),
        CalGuideRow(
          'Reverse plank / table-top',
          '3×20–30 s',
          'Shoulder-extension strength',
        ),
        CalGuideRow(
          'Superman holds',
          '3×20–30 s',
          'Glute and back-extension endurance',
        ),
        CalGuideRow('Pull-ups and chin-ups', '4×5–8', 'Lats and biceps'),
        CalGuideRow(
          'Biceps conditioning (ring curls)',
          '2×10–12',
          'Tendon resilience',
        ),
      ],
      troubleshooting: [
        CalGuideRow(
          'Pain in front of shoulder / biceps tendon',
          'Too much extension, poor scap control',
          'Reduce range (feet-assisted German hang), shorten holds, stop if painful; see a physio if >1 week.',
        ),
        CalGuideRow(
          'Hips pike or sag',
          'Weak glutes / no body line',
          'Squeeze glutes; practise hollow→arch; stay at the tuck stage longer.',
        ),
        CalGuideRow(
          'Can\'t rotate back from inverted hang',
          'Poor skin-the-cat control',
          'Do tucked, slow skin the cats with spotter or band.',
        ),
        CalGuideRow('Arms bend', 'Fatigue', 'Shorten holds; train fresh.'),
        CalGuideRow(
          'Dizzy / head pressure',
          'Inverted exposure',
          'Shorter exposures; breathe; skip if medical risk.',
        ),
        CalGuideRow(
          'Elbow pain',
          'Medial elbow / biceps tendon overload',
          'Cut volume 30–40%; avoid max holds; controlled eccentrics; consult a physio.',
        ),
        CalGuideRow(
          'Lower back arches excessively',
          'Lumbar over-extension',
          'Tuck pelvis, glutes on; return to advanced tuck.',
        ),
      ],
      safety: [
        'Not medical advice. Avoid or get clearance with any history of shoulder instability or dislocation, or bicep-tendon issues.',
        'The shoulder-extension demand is high: enter gradually and never force end-range.',
        'Stop for sharp pain, tingling or numbness. Mats under the bar; learn to exit safely.',
      ],
      faq: [
        CalTextPair(
          'Do I need a flexible chest/shoulders?',
          'You need comfortable shoulder extension; build it with supported German hangs, not forced stretches.',
        ),
        CalTextPair('Bar or rings?', 'Start on a bar; rings add instability.'),
        CalTextPair(
          'How long per session?',
          'Short: the holds are intense; 15–20 min of skill work is plenty.',
        ),
        CalTextPair(
          'Can I train it with front lever?',
          'Yes, on different days or after levers; limit to 2 straight-arm skills per day.',
        ),
        CalTextPair(
          'How do I advance?',
          'Hit the \'Advance when\' standard twice in a row with clean form.',
        ),
      ],
    ),
  ];
}
