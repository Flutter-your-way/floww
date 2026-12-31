import 'package:floww/core/yoga/data/yoga_postures_data.dart';
import 'package:floww/core/yoga/models/surya_namaskar_step.dart';
import 'package:floww/core/yoga/models/yoga_caution.dart';
import 'package:floww/core/yoga/models/yoga_class_section.dart';
import 'package:floww/core/yoga/models/yoga_course_week.dart';
import 'package:floww/core/training_content/data/generated/training_codecs.dart';
import 'package:floww/core/training_content/models/content_reader.dart';
import 'package:floww/core/training_content/services/training_content.dart';

class YogaPillar {
  const YogaPillar({required this.name, required this.meaning});

  final String name;
  final String meaning;
}

class YogaModuleData {
  YogaModuleData._();

  static const String suryaKey = 'surya';
  static const String stepsGroup = 'steps';
  static const String copyKey = 'copy';
  static const String cautionsKey = 'cautions';
  static const String weekKey = 'week';

  static final Map<String, dynamic> copyBase = {
    'brand': brandBase,
    'brandLong': brandLongBase,
    'title': titleBase,
    'subtitle': subtitleBase,
    'motto': mottoBase,
    'disclaimer': disclaimerBase,
    'publicationNote': publicationNoteBase,
    'teachingNote': teachingNoteBase,
    'suryaIntro': suryaIntroBase,
    'learningGoals': learningGoalsBase,
    'safetyEssentials': safetyEssentialsBase,
    'suryaPacing': suryaPacingBase,
    'selfCheckStatements': selfCheckStatementsBase,
    'reflectionQuestions': reflectionQuestionsBase,
    'classMinutes': classMinutesBase,
    'shortClassMinutes': shortClassMinutesBase,
    'longClassMinutes': longClassMinutesBase,
    'pillars': [
      for (final pillar in pillarsBase)
        {'name': pillar.name, 'meaning': pillar.meaning},
    ],
  };

  static ContentReader get _module => ContentReader(
    TrainingContent.patchOf(
          TrainingContent.yoga,
          TrainingContent.module,
          copyKey,
        ) ??
        const {},
    copyBase,
  );

  static ContentReader get _cautions => ContentReader(
    TrainingContent.patchOf(
          TrainingContent.yoga,
          TrainingContent.module,
          cautionsKey,
        ) ??
        const {},
  );

  static const String courseId = 'hatha-beginner';
  static const String programId = 'nyasp-hatha-foundations';
  static const String brandBase = 'NYASP';

  static String get brand => _module.text('brand');
  static const String brandLongBase = "Neha's Yoga Aatman Sattva Prana";

  static String get brandLong => _module.text('brandLong');
  static const String titleBase = 'Hatha Yoga: Beginner';

  static String get title => _module.text('title');
  static const String subtitleBase =
      'Expanded asana library • Surya Namaskar • 35–45 minute class';

  static String get subtitle => _module.text('subtitle');
  static const String mottoBase =
      'Move with steadiness. Breathe without force. Honour your limits.';

  static String get motto => _module.text('motto');
  static const int classMinutesBase = 40;

  static int get classMinutes => _module.whole('classMinutes');
  static const int shortClassMinutesBase = 35;

  static int get shortClassMinutes => _module.whole('shortClassMinutes');
  static const int longClassMinutesBase = 45;

  static int get longClassMinutes => _module.whole('longClassMinutes');

  static List<YogaPillar> get pillars => _module.items(
    'pillars',
    (reader) =>
        YogaPillar(name: reader.text('name'), meaning: reader.text('meaning')),
  );

  static const List<YogaPillar> pillarsBase = [
    YogaPillar(name: 'Aatman', meaning: 'inner awareness'),
    YogaPillar(name: 'Sattva', meaning: 'clarity and balance'),
    YogaPillar(name: 'Prana', meaning: 'breath and vitality'),
  ];

  static List<String> get learningGoals => _module.texts('learningGoals');

  static const List<String> learningGoalsBase = [
    'Learn a wider range of standing, seated, kneeling and supine postures.',
    'Practise a gentle, modified Surya Namaskar sequence with clear '
        'transition options.',
    'Build a balanced class with arrival, warm-up, asana, breath awareness '
        'and relaxation.',
    'Use props and modifications rather than forcing range of motion.',
  ];

  static List<String> get safetyEssentials => _module.texts('safetyEssentials');

  static const List<String> safetyEssentialsBase = [
    'Practise on a stable, non-slip surface.',
    'Keep the breath comfortable and movements controlled.',
    'Stop for sharp pain, dizziness, chest pain, unusual breathlessness, '
        'numbness or feeling faint.',
    'Avoid forcing knees, hips, spine, wrists or shoulders.',
    'Active shoulder pain or injury is a reason to skip Surya Namaskar and '
        'weight-bearing poses such as Plank, Chaturanga and Downward-Facing '
        'Dog until appropriately assessed and pain-free.',
    'For knee discomfort, avoid deep knee flexion and lunging; use padding '
        'and alternatives.',
    'Pregnancy, recent surgery, injury or significant health conditions may '
        'require individual advice.',
  ];

  static Map<YogaCaution, String> get cautionNotes => {
    for (final caution in YogaCaution.values)
      if (cautionNotesBase[caution] case final base?)
        caution: _cautions.text(caution.name).isEmpty
            ? base
            : _cautions.text(caution.name),
  };

  static const Map<YogaCaution, String> cautionNotesBase = {
    YogaCaution.shoulder:
        'Shoulder: WAVE replaces Surya Namaskar with the standing arm-and-'
        'spine warm-up and skips weight-bearing on the arms.',
    YogaCaution.knee:
        'Knee: kneeling is replaced with seated alternatives and standing '
        'poses avoid deep knee bends.',
    YogaCaution.wrist:
        'Wrist: tabletop poses are replaced with seated alternatives.',
    YogaCaution.back:
        'Back: Low Cobra and Bridge are swapped for gentler options.',
    YogaCaution.neck:
        'Neck: keep neck turns within comfort; Bridge becomes pelvic tilts.',
  };

  static const String disclaimerBase =
      'This guide is educational and is not a substitute for medical advice, '
      'personalised instruction or a teacher-training qualification.';

  static String get disclaimer => _module.text('disclaimer');

  static const String publicationNoteBase =
      'Asana names and variations differ between yoga traditions. This module '
      'is a learning resource, not a certification syllabus, and should be '
      'reviewed by a qualified yoga teacher.';

  static String get publicationNote => _module.text('publicationNote');

  static const String teachingNoteBase =
      'For a 35-minute class, Surya Namaskar is reduced to 2 rounds with '
      'shorter holds. For a 45-minute class, relaxation and transitions are '
      'extended rather than adding intensity.';

  static String get teachingNote => _module.text('teachingNote');

  static const String suryaIntroBase =
      'Surya Namaskar (Sun Salutation) links movement and breath. This '
      'beginner variation reduces loading and avoids a deep lunge. It is not '
      'suitable for everyone, especially people with active wrist, shoulder, '
      'back or knee symptoms.';

  static String get suryaIntro => _module.text('suryaIntro');

  static List<String> get suryaPacing => _module.texts('suryaPacing');

  static const List<String> suryaPacingBase = [
    'Start with 2 slow rounds, resting between rounds.',
    'Coordinate movement with an easy breath, but never hold the breath to '
        'keep up.',
    'A round can be shortened or replaced by the standing arm-and-spine '
        'warm-up.',
    'Avoid using this sequence as a fitness challenge.',
  ];

  static final ContentCache<List<SuryaNamaskarStep>> _steps = ContentCache(
    () => TrainingContent.replacedRows(
      domain: TrainingContent.yoga,
      collection: suryaKey,
      base: suryaStepsBase,
      groupOf: (_) => stepsGroup,
      identityOf: (_) => const {},
      fromJson: suryaNamaskarStepFrom,
    ),
  );

  static List<SuryaNamaskarStep> get suryaSteps => _steps.value;

  static const List<SuryaNamaskarStep> suryaStepsBase = [
    SuryaNamaskarStep(
      number: 1,
      name: 'Prayer Pose',
      sanskritName: 'Pranamasana',
      instruction:
          'Stand tall in Tadasana, hands at the chest. Breathe naturally.',
    ),
    SuryaNamaskarStep(
      number: 2,
      name: 'Raised Arms',
      sanskritName: 'Hasta Uttanasana',
      instruction:
          'Inhale and raise arms only within a pain-free range. Do not force '
          'an overhead reach; hands may stay at the chest.',
    ),
    SuryaNamaskarStep(
      number: 3,
      name: 'Forward Fold',
      sanskritName: 'Uttanasana',
      instruction:
          'Exhale and hinge at the hips with knees bent. Hands rest on '
          'thighs, blocks or a chair; avoid pulling on the spine.',
    ),
    SuryaNamaskarStep(
      number: 4,
      name: 'Half Lift',
      sanskritName: 'Ardha Uttanasana',
      instruction:
          'Inhale, lengthen the spine and place hands on shins or blocks. '
          'Keep the neck long.',
    ),
    SuryaNamaskarStep(
      number: 5,
      name: 'Supported transition',
      instruction:
          'Exhale, bend the knees and bring hands to a chair or wall. Step '
          'back only if comfortable; for a knee- or shoulder-friendly option, '
          'return to standing instead.',
    ),
    SuryaNamaskarStep(
      number: 6,
      name: 'Optional tabletop',
      instruction:
          'If wrists, shoulders and knees are comfortable, lower to hands and '
          'knees with padding. Skip this step if kneeling or loading the arms '
          'hurts.',
      isOptional: true,
      cautions: {YogaCaution.knee, YogaCaution.wrist, YogaCaution.shoulder},
    ),
    SuryaNamaskarStep(
      number: 7,
      name: 'Gentle prone rest / low Cobra',
      instruction:
          'If comfortable, lie on the belly and lift the chest a little with '
          'elbows bent. Omit if there is shoulder or back discomfort.',
      isOptional: true,
      cautions: {
        YogaCaution.knee,
        YogaCaution.wrist,
        YogaCaution.shoulder,
        YogaCaution.back,
      },
    ),
    SuryaNamaskarStep(
      number: 8,
      name: 'Return to standing',
      instruction:
          'Move back through tabletop or use the chair/wall support to return '
          'to a bent-knee forward fold, then slowly rise.',
    ),
    SuryaNamaskarStep(
      number: 9,
      name: 'Raised Arms variation',
      sanskritName: 'Hasta Uttanasana',
      instruction:
          'Inhale and lift the arms only as far as comfortable, or keep hands '
          'at the chest.',
    ),
    SuryaNamaskarStep(
      number: 10,
      name: 'Prayer Pose',
      sanskritName: 'Pranamasana',
      instruction:
          'Exhale, return hands to the chest and pause. This completes one '
          'adapted round.',
    ),
  ];

  static final ContentCache<List<YogaCourseWeek>> _weeks = ContentCache(
    () => TrainingContent.merged(
      domain: TrainingContent.yoga,
      collection: TrainingContent.weeks,
      base: weeksBase,
      keyOf: (week) => '${week.number}',
      toJson: yogaCourseWeekTo,
      fromJson: yogaCourseWeekFrom,
      keyField: weekKey,
    ),
  );

  static List<YogaCourseWeek> get weeks => _weeks.value;

  static const List<YogaCourseWeek> weeksBase = [
    YogaCourseWeek(
      number: 1,
      title: 'Familiarity',
      summary:
          'Tadasana, Sukhasana, seated mobility, Cat–Cow or seated '
          'alternative, Apanasana and Savasana. Learn safe transitions.',
      sections: {
        YogaClassSection.arrival: [YogaPosturesData.breathAwarenessId],
        YogaClassSection.warmUp: [
          'neck-turns',
          'shoulder-rolls',
          'wrist-ankle-circles',
          'seated-side-bend',
        ],
        YogaClassSection.standing: ['tadasana'],
        YogaClassSection.kneeling: ['cat-cow'],
        YogaClassSection.seated: ['sukhasana'],
        YogaClassSection.supine: ['apanasana'],
        YogaClassSection.relaxation: [YogaPosturesData.savasanaId],
      },
    ),
    YogaCourseWeek(
      number: 2,
      title: 'Mobility',
      summary:
          'Add supported Triangle, Tree Pose, Baddha Konasana, gentle seated '
          'twist and supine twist.',
      sections: {
        YogaClassSection.arrival: [YogaPosturesData.breathAwarenessId],
        YogaClassSection.warmUp: [
          'neck-turns',
          'shoulder-rolls',
          'wrist-ankle-circles',
          'seated-side-bend',
        ],
        YogaClassSection.standing: ['tadasana', 'tree-pose', 'trikonasana'],
        YogaClassSection.kneeling: ['cat-cow'],
        YogaClassSection.seated: [
          'sukhasana',
          'baddha-konasana',
          'bharadvajasana',
        ],
        YogaClassSection.supine: ['apanasana', 'supta-matsyendrasana'],
        YogaClassSection.relaxation: [YogaPosturesData.savasanaId],
      },
    ),
    YogaCourseWeek(
      number: 3,
      title: 'Gentle strength and flow',
      summary:
          'Introduce 2 rounds of modified Surya Namaskar, low Bridge and '
          'optional Bird Dog if pain-free.',
      suryaRounds: 2,
      sections: {
        YogaClassSection.arrival: [YogaPosturesData.breathAwarenessId],
        YogaClassSection.warmUp: [
          'neck-turns',
          'shoulder-rolls',
          'wrist-ankle-circles',
          'seated-cat-cow',
        ],
        YogaClassSection.suryaNamaskar: [YogaPosturesData.suryaNamaskarId],
        YogaClassSection.standing: ['tadasana', 'tree-pose', 'trikonasana'],
        YogaClassSection.kneeling: ['cat-cow', 'bird-dog'],
        YogaClassSection.seated: ['baddha-konasana', 'bharadvajasana'],
        YogaClassSection.supine: [
          'apanasana',
          'supta-matsyendrasana',
          'setu-bandha',
        ],
        YogaClassSection.relaxation: [YogaPosturesData.savasanaId],
      },
    ),
    YogaCourseWeek(
      number: 4,
      title: 'Build a complete class',
      summary:
          'Practise the 35–45 minute class with modifications and longer '
          'relaxation. Progress only when breathing and movement remain '
          'comfortable.',
      suryaRounds: 3,
      sections: {
        YogaClassSection.arrival: [YogaPosturesData.breathAwarenessId],
        YogaClassSection.warmUp: [
          'neck-turns',
          'shoulder-rolls',
          'wrist-ankle-circles',
          'seated-side-bend',
          'seated-cat-cow',
        ],
        YogaClassSection.suryaNamaskar: [YogaPosturesData.suryaNamaskarId],
        YogaClassSection.standing: [
          'tadasana',
          'parsva-tadasana',
          'tree-pose',
          'warrior-two',
        ],
        YogaClassSection.kneeling: ['cat-cow', 'bird-dog', 'childs-pose'],
        YogaClassSection.seated: [
          'dandasana',
          'baddha-konasana',
          'bharadvajasana',
          'paschimottanasana',
        ],
        YogaClassSection.supine: [
          'apanasana',
          'supta-matsyendrasana',
          'setu-bandha',
        ],
        YogaClassSection.relaxation: [YogaPosturesData.savasanaId],
      },
    ),
  ];

  static List<String> get selfCheckStatements =>
      _module.texts('selfCheckStatements');

  static const List<String> selfCheckStatementsBase = [
    'I could breathe comfortably.',
    'I knew when to modify or stop.',
    'I entered and left poses slowly.',
    'I used support when needed.',
    'I finished feeling settled rather than strained.',
  ];

  static List<String> get reflectionQuestions =>
      _module.texts('reflectionQuestions');

  static const List<String> reflectionQuestionsBase = [
    'What felt steady?',
    'Where did I need a modification?',
    'Did I breathe comfortably throughout?',
  ];

  static const int selfCheckMin = 1;
  static const int selfCheckMax = 5;
  static const String selfCheckMinLabel = 'Not yet';
  static const String selfCheckMaxLabel = 'Comfortable';

  static YogaCourseWeek weekAt(int number) {
    final index = (number - 1).clamp(0, weeks.length - 1);
    return weeks[index];
  }

  static int startWeekFor(String experienceLevel) =>
      switch (experienceLevel.trim().toLowerCase()) {
        'intermediate' => 2,
        'advanced' => 3,
        _ => 1,
      };
}
