import 'package:floww/core/calisthenics/models/cal_exercise.dart';
import 'package:floww/core/calisthenics/models/cal_gear.dart';
import 'package:floww/core/calisthenics/models/cal_guide.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/cal_reference.dart';
import 'package:floww/core/calisthenics/models/cal_schedule.dart';
import 'package:floww/core/calisthenics/models/cal_session_row.dart';
import 'package:floww/core/calisthenics/models/cal_skill.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';
import 'package:floww/core/gym/models/gym_exercise.dart';
import 'package:floww/core/gym/models/gym_period_week.dart';
import 'package:floww/core/gym/models/gym_program.dart';
import 'package:floww/core/gym/models/gym_routine.dart';
import 'package:floww/core/gym/models/gym_session_row.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';
import 'package:floww/core/training_content/models/content_reader.dart';
import 'package:floww/core/yoga/models/surya_namaskar_step.dart';
import 'package:floww/core/yoga/models/yoga_caution.dart';
import 'package:floww/core/yoga/models/yoga_class_section.dart';
import 'package:floww/core/yoga/models/yoga_course_week.dart';
import 'package:floww/core/yoga/models/yoga_family.dart';
import 'package:floww/core/yoga/models/yoga_posture.dart';
import 'package:floww/core/yoga/models/yoga_prop.dart';

GymExercise gymExerciseFrom(ContentReader r) => GymExercise(
  id: r.text('id'),
  name: r.text('name'),
  pattern: r.choice('pattern', GymPattern.values),
  subPattern: r.text('subPattern'),
  muscle: r.text('muscle'),
  primaryMuscles: r.text('primaryMuscles'),
  minLevel: r.choice('minLevel', CalLevel.values),
  equipment: r.text('equipment'),
  basicOk: r.flag('basicOk'),
  homeOk: r.flag('homeOk'),
  isCompound: r.flag('isCompound'),
  dose: r.text('dose'),
  unit: r.choice('unit', GymUnit.values),
  rest: r.whole('rest'),
  increment: r.text('increment'),
  tags: r.choices('tags', GymLoadTag.values),
  cues: r.text('cues'),
  errors: r.text('errors'),
  regressionId: r.textOrNull('regressionId'),
  progressionId: r.textOrNull('progressionId'),
  basicSwapId: r.textOrNull('basicSwapId'),
  homeSwapId: r.textOrNull('homeSwapId'),
  caution: r.text('caution'),
);

Map<String, dynamic> gymExerciseTo(GymExercise v) => {
  'id': v.id,
  'name': v.name,
  'pattern': v.pattern.name,
  'subPattern': v.subPattern,
  'muscle': v.muscle,
  'primaryMuscles': v.primaryMuscles,
  'minLevel': v.minLevel.name,
  'equipment': v.equipment,
  'basicOk': v.basicOk,
  'homeOk': v.homeOk,
  'isCompound': v.isCompound,
  'dose': v.dose,
  'unit': v.unit.name,
  'rest': v.rest,
  'increment': v.increment,
  'tags': [for (final e in v.tags) e.name],
  'cues': v.cues,
  'errors': v.errors,
  'regressionId': v.regressionId,
  'progressionId': v.progressionId,
  'basicSwapId': v.basicSwapId,
  'homeSwapId': v.homeSwapId,
  'caution': v.caution,
};

GymProgramDay gymProgramDayFrom(ContentReader r) => GymProgramDay(
  programId: r.text('programId'),
  index: r.whole('index'),
  label: r.text('label'),
  name: r.text('name'),
  weekday: r.whole('weekday'),
  isOptional: r.flag('isOptional'),
  isKey: r.flag('isKey'),
  totalMinutes: r.number('totalMinutes'),
  warmUpMinutes: r.number('warmUpMinutes'),
  floorMinutes: r.numberOrNull('floorMinutes'),
);

Map<String, dynamic> gymProgramDayTo(GymProgramDay v) => {
  'programId': v.programId,
  'index': v.index,
  'label': v.label,
  'name': v.name,
  'weekday': v.weekday,
  'isOptional': v.isOptional,
  'isKey': v.isKey,
  'totalMinutes': v.totalMinutes,
  'warmUpMinutes': v.warmUpMinutes,
  'floorMinutes': v.floorMinutes,
};

GymProgram gymProgramFrom(ContentReader r) => GymProgram(
  id: r.text('id'),
  level: r.choice('level', CalLevel.values),
  name: r.text('name'),
  tagline: r.text('tagline'),
  weeks: r.whole('weeks'),
  daysPerWeek: r.whole('daysPerWeek'),
  sessionLength: r.text('sessionLength'),
  minMinutes: r.whole('minMinutes'),
  budgetMinutes: r.whole('budgetMinutes'),
  split: r.text('split'),
  goal: r.text('goal'),
  equipment: r.text('equipment'),
  entry: r.text('entry'),
  exit: r.text('exit'),
  days: r.items('days', gymProgramDayFrom),
);

Map<String, dynamic> gymProgramTo(GymProgram v) => {
  'id': v.id,
  'level': v.level.name,
  'name': v.name,
  'tagline': v.tagline,
  'weeks': v.weeks,
  'daysPerWeek': v.daysPerWeek,
  'sessionLength': v.sessionLength,
  'minMinutes': v.minMinutes,
  'budgetMinutes': v.budgetMinutes,
  'split': v.split,
  'goal': v.goal,
  'equipment': v.equipment,
  'entry': v.entry,
  'exit': v.exit,
  'days': [for (final e in v.days) gymProgramDayTo(e)],
};

GymDrill gymDrillFrom(ContentReader r) => GymDrill(
  id: r.text('id'),
  blockId: r.text('blockId'),
  block: r.text('block'),
  name: r.text('name'),
  dose: r.text('dose'),
  minutes: r.number('minutes'),
  purpose: r.text('purpose'),
);

Map<String, dynamic> gymDrillTo(GymDrill v) => {
  'id': v.id,
  'blockId': v.blockId,
  'block': v.block,
  'name': v.name,
  'dose': v.dose,
  'minutes': v.minutes,
  'purpose': v.purpose,
};

GymRoutineStep gymRoutineStepFrom(ContentReader r) => GymRoutineStep(
  programId: r.text('programId'),
  day: r.whole('day'),
  seq: r.whole('seq'),
  isWarmUp: r.flag('isWarmUp'),
  drillId: r.text('drillId'),
);

Map<String, dynamic> gymRoutineStepTo(GymRoutineStep v) => {
  'programId': v.programId,
  'day': v.day,
  'seq': v.seq,
  'isWarmUp': v.isWarmUp,
  'drillId': v.drillId,
};

GymSessionRow gymSessionRowFrom(ContentReader r) => GymSessionRow(
  programId: r.text('programId'),
  day: r.whole('day'),
  block: r.choice('block', GymBlock.values),
  exerciseId: r.text('exerciseId'),
  name: r.text('name'),
  pattern: r.choice('pattern', GymPattern.values),
  sets: r.whole('sets'),
  min: r.whole('min'),
  max: r.whole('max'),
  unit: r.choice('unit', GymUnit.values),
  rest: r.whole('rest'),
  effort: r.text('effort'),
  loadGuide: r.text('loadGuide'),
  rule: r.text('rule'),
  tags: r.choices('tags', GymLoadTag.values),
  isMainLift: r.flag('isMainLift'),
  estMinutes: r.number('estMinutes'),
  muscle: r.text('muscle'),
);

Map<String, dynamic> gymSessionRowTo(GymSessionRow v) => {
  'programId': v.programId,
  'day': v.day,
  'block': v.block.name,
  'exerciseId': v.exerciseId,
  'name': v.name,
  'pattern': v.pattern.name,
  'sets': v.sets,
  'min': v.min,
  'max': v.max,
  'unit': v.unit.name,
  'rest': v.rest,
  'effort': v.effort,
  'loadGuide': v.loadGuide,
  'rule': v.rule,
  'tags': [for (final e in v.tags) e.name],
  'isMainLift': v.isMainLift,
  'estMinutes': v.estMinutes,
  'muscle': v.muscle,
};

GymPeriodWeek gymPeriodWeekFrom(ContentReader r) => GymPeriodWeek(
  programId: r.text('programId'),
  week: r.whole('week'),
  phase: r.text('phase'),
  multiplier: r.number('multiplier'),
  effort: r.text('effort'),
  note: r.text('note'),
);

Map<String, dynamic> gymPeriodWeekTo(GymPeriodWeek v) => {
  'programId': v.programId,
  'week': v.week,
  'phase': v.phase,
  'multiplier': v.multiplier,
  'effort': v.effort,
  'note': v.note,
};

CalExercise calExerciseFrom(ContentReader r) => CalExercise(
  id: r.text('id'),
  name: r.text('name'),
  category: r.choice('category', CalCategory.values),
  subPattern: r.text('subPattern'),
  levels: r.choices('levels', CalLevel.values),
  minLevel: r.choiceOrNull('minLevel', CalLevel.values),
  skillId: r.textOrNull('skillId'),
  stage: r.wholeOrNull('stage'),
  equipment: r.texts('equipment'),
  needs: r.choiceSets('needs', CalGear.values),
  muscles: r.text('muscles'),
  shares: r.shares('shares'),
  type: r.choice('type', CalExerciseType.values),
  dose: r.text('dose'),
  unit: r.choice('unit', CalUnit.values),
  rest: r.whole('rest'),
  cues: r.text('cues'),
  errors: r.text('errors'),
  regressionId: r.textOrNull('regressionId'),
  progressionId: r.textOrNull('progressionId'),
  caution: r.text('caution'),
  mediaUrl: r.textOrNull('mediaUrl'),
  tags: r.texts('tags'),
);

Map<String, dynamic> calExerciseTo(CalExercise v) => {
  'id': v.id,
  'name': v.name,
  'category': v.category.name,
  'subPattern': v.subPattern,
  'levels': [for (final e in v.levels) e.name],
  'minLevel': v.minLevel?.name,
  'skillId': v.skillId,
  'stage': v.stage,
  'equipment': v.equipment,
  'needs': [
    for (final any in v.needs) [for (final e in any) e.name],
  ],
  'muscles': v.muscles,
  'shares': v.shares,
  'type': v.type.name,
  'dose': v.dose,
  'unit': v.unit.name,
  'rest': v.rest,
  'cues': v.cues,
  'errors': v.errors,
  'regressionId': v.regressionId,
  'progressionId': v.progressionId,
  'caution': v.caution,
  'mediaUrl': v.mediaUrl,
  'tags': v.tags,
};

CalProgramDay calProgramDayFrom(ContentReader r) => CalProgramDay(
  programId: r.text('programId'),
  index: r.whole('index'),
  label: r.text('label'),
  name: r.text('name'),
  weekday: r.whole('weekday'),
  isOptional: r.flag('isOptional'),
);

Map<String, dynamic> calProgramDayTo(CalProgramDay v) => {
  'programId': v.programId,
  'index': v.index,
  'label': v.label,
  'name': v.name,
  'weekday': v.weekday,
  'isOptional': v.isOptional,
};

CalProgram calProgramFrom(ContentReader r) => CalProgram(
  id: r.text('id'),
  level: r.choice('level', CalLevel.values),
  name: r.text('name'),
  tagline: r.text('tagline'),
  weeks: r.whole('weeks'),
  sessionsPerWeek: r.whole('sessionsPerWeek'),
  sessionLength: r.text('sessionLength'),
  minMinutes: r.whole('minMinutes'),
  maxMinutes: r.whole('maxMinutes'),
  split: r.text('split'),
  goal: r.text('goal'),
  equipment: r.text('equipment'),
  entry: r.text('entry'),
  exit: r.text('exit'),
  structure: r.choice('structure', CalStructure.values),
  status: r.text('status'),
  isAddOn: r.flag('isAddOn'),
);

Map<String, dynamic> calProgramTo(CalProgram v) => {
  'id': v.id,
  'level': v.level.name,
  'name': v.name,
  'tagline': v.tagline,
  'weeks': v.weeks,
  'sessionsPerWeek': v.sessionsPerWeek,
  'sessionLength': v.sessionLength,
  'minMinutes': v.minMinutes,
  'maxMinutes': v.maxMinutes,
  'split': v.split,
  'goal': v.goal,
  'equipment': v.equipment,
  'entry': v.entry,
  'exit': v.exit,
  'structure': v.structure.name,
  'status': v.status,
  'isAddOn': v.isAddOn,
};

CalSessionRow calSessionRowFrom(ContentReader r) => CalSessionRow(
  programId: r.text('programId'),
  week: r.wholeOrNull('week'),
  day: r.whole('day'),
  block: r.choice('block', CalBlock.values),
  exerciseId: r.text('exerciseId'),
  name: r.text('name'),
  pattern: r.choice('pattern', CalPattern.values),
  sets: r.whole('sets'),
  min: r.numberOrNull('min'),
  max: r.numberOrNull('max'),
  unit: r.choice('unit', CalUnit.values),
  rest: r.whole('rest'),
  effort: r.text('effort'),
  note: r.text('note'),
  tags: r.choices('tags', CalLoadTag.values),
  estMinutes: r.number('estMinutes'),
  slot: r.textOrNull('slot'),
  mainLift: r.flagOrNull('mainLift'),
);

Map<String, dynamic> calSessionRowTo(CalSessionRow v) => {
  'programId': v.programId,
  'week': v.week,
  'day': v.day,
  'block': v.block.name,
  'exerciseId': v.exerciseId,
  'name': v.name,
  'pattern': v.pattern.name,
  'sets': v.sets,
  'min': v.min,
  'max': v.max,
  'unit': v.unit.name,
  'rest': v.rest,
  'effort': v.effort,
  'note': v.note,
  'tags': [for (final e in v.tags) e.name],
  'estMinutes': v.estMinutes,
  'slot': v.slot,
  'mainLift': v.mainLift,
};

CalPeriodWeek calPeriodWeekFrom(ContentReader r) => CalPeriodWeek(
  programId: r.text('programId'),
  week: r.whole('week'),
  phase: r.text('phase'),
  multiplier: r.number('multiplier'),
  effectiveSets: r.whole('effectiveSets'),
  effort: r.text('effort'),
  note: r.text('note'),
);

Map<String, dynamic> calPeriodWeekTo(CalPeriodWeek v) => {
  'programId': v.programId,
  'week': v.week,
  'phase': v.phase,
  'multiplier': v.multiplier,
  'effectiveSets': v.effectiveSets,
  'effort': v.effort,
  'note': v.note,
};

CalRoutineStep calRoutineStepFrom(ContentReader r) => CalRoutineStep(
  programId: r.text('programId'),
  day: r.whole('day'),
  seq: r.whole('seq'),
  phase: r.choice('phase', CalRoutinePhase.values),
  blockId: r.text('blockId'),
  drillId: r.text('drillId'),
  name: r.text('name'),
  dose: r.text('dose'),
  minutes: r.number('minutes'),
  purpose: r.text('purpose'),
);

Map<String, dynamic> calRoutineStepTo(CalRoutineStep v) => {
  'programId': v.programId,
  'day': v.day,
  'seq': v.seq,
  'phase': v.phase.name,
  'blockId': v.blockId,
  'drillId': v.drillId,
  'name': v.name,
  'dose': v.dose,
  'minutes': v.minutes,
  'purpose': v.purpose,
};

CalDrill calDrillFrom(ContentReader r) => CalDrill(
  id: r.text('id'),
  name: r.text('name'),
  purpose: r.text('purpose'),
);

Map<String, dynamic> calDrillTo(CalDrill v) => {
  'id': v.id,
  'name': v.name,
  'purpose': v.purpose,
};

CalSkill calSkillFrom(ContentReader r) => CalSkill(
  id: r.text('id'),
  name: r.text('name'),
  tier: r.whole('tier'),
  stageCount: r.whole('stageCount'),
  levelsCovered: r.text('levelsCovered'),
  prerequisite: r.text('prerequisite'),
  jointStress: r.text('jointStress'),
  timeToMaster: r.text('timeToMaster'),
  equipment: r.text('equipment'),
  guide: r.text('guide'),
  notes: r.text('notes'),
);

Map<String, dynamic> calSkillTo(CalSkill v) => {
  'id': v.id,
  'name': v.name,
  'tier': v.tier,
  'stageCount': v.stageCount,
  'levelsCovered': v.levelsCovered,
  'prerequisite': v.prerequisite,
  'jointStress': v.jointStress,
  'timeToMaster': v.timeToMaster,
  'equipment': v.equipment,
  'guide': v.guide,
  'notes': v.notes,
};

CalSkillStage calSkillStageFrom(ContentReader r) => CalSkillStage(
  id: r.text('id'),
  skillId: r.text('skillId'),
  stage: r.whole('stage'),
  level: r.choice('level', CalLevel.values),
  exerciseId: r.text('exerciseId'),
  name: r.text('name'),
  sets: r.whole('sets'),
  min: r.number('min'),
  max: r.number('max'),
  unit: r.choice('unit', CalUnit.values),
  rest: r.whole('rest'),
  perWeek: r.whole('perWeek'),
  advanceWhen: r.text('advanceWhen'),
  cues: r.text('cues'),
  errors: r.text('errors'),
);

Map<String, dynamic> calSkillStageTo(CalSkillStage v) => {
  'id': v.id,
  'skillId': v.skillId,
  'stage': v.stage,
  'level': v.level.name,
  'exerciseId': v.exerciseId,
  'name': v.name,
  'sets': v.sets,
  'min': v.min,
  'max': v.max,
  'unit': v.unit.name,
  'rest': v.rest,
  'perWeek': v.perWeek,
  'advanceWhen': v.advanceWhen,
  'cues': v.cues,
  'errors': v.errors,
};

CalReadinessItem calReadinessItemFrom(ContentReader r) => CalReadinessItem(
  name: r.text('name'),
  unit: r.text('unit'),
  minimum: r.number('minimum'),
  why: r.text('why'),
);

Map<String, dynamic> calReadinessItemTo(CalReadinessItem v) => {
  'name': v.name,
  'unit': v.unit,
  'minimum': v.minimum,
  'why': v.why,
};

CalGuideStage calGuideStageFrom(ContentReader r) => CalGuideStage(
  name: r.text('name'),
  stage: r.whole('stage'),
  level: r.text('level'),
  prescription: r.text('prescription'),
  rest: r.whole('rest'),
  weeks: r.text('weeks'),
  advanceWhen: r.text('advanceWhen'),
  cues: r.text('cues'),
);

Map<String, dynamic> calGuideStageTo(CalGuideStage v) => {
  'name': v.name,
  'stage': v.stage,
  'level': v.level,
  'prescription': v.prescription,
  'rest': v.rest,
  'weeks': v.weeks,
  'advanceWhen': v.advanceWhen,
  'cues': v.cues,
};

CalGuideItem calGuideItemFrom(ContentReader r) => CalGuideItem(
  name: r.text('name'),
  prescription: r.text('prescription'),
  note: r.text('note'),
  rest: r.whole('rest'),
);

Map<String, dynamic> calGuideItemTo(CalGuideItem v) => {
  'name': v.name,
  'prescription': v.prescription,
  'note': v.note,
  'rest': v.rest,
};

CalGuideSession calGuideSessionFrom(ContentReader r) => CalGuideSession(
  title: r.text('title'),
  items: r.items('items', calGuideItemFrom),
);

Map<String, dynamic> calGuideSessionTo(CalGuideSession v) => {
  'title': v.title,
  'items': [for (final e in v.items) calGuideItemTo(e)],
};

CalGuideWeek calGuideWeekFrom(ContentReader r) => CalGuideWeek(
  label: r.text('label'),
  sets: r.whole('sets'),
  seconds: r.whole('seconds'),
  effort: r.text('effort'),
  note: r.text('note'),
);

Map<String, dynamic> calGuideWeekTo(CalGuideWeek v) => {
  'label': v.label,
  'sets': v.sets,
  'seconds': v.seconds,
  'effort': v.effort,
  'note': v.note,
};

CalGuideRow calGuideRowFrom(ContentReader r) =>
    CalGuideRow(r.text('first'), r.text('second'), r.text('third'));

Map<String, dynamic> calGuideRowTo(CalGuideRow v) => {
  'first': v.first,
  'second': v.second,
  'third': v.third,
};

CalGuide calGuideFrom(ContentReader r) => CalGuide(
  skillId: r.text('skillId'),
  title: r.text('title'),
  intro: r.text('intro'),
  overview: r.items('overview', calTextPairFrom),
  readiness: r.items('readiness', calReadinessItemFrom),
  readinessNote: r.text('readinessNote'),
  ladder: r.items('ladder', calGuideStageFrom),
  ladderNote: r.text('ladderNote'),
  microcycle: r.items('microcycle', calGuideSessionFrom),
  wave: r.items('wave', calGuideWeekFrom),
  waveNote: r.text('waveNote'),
  support: r.items('support', calGuideRowFrom),
  troubleshooting: r.items('troubleshooting', calGuideRowFrom),
  safety: r.texts('safety'),
  faq: r.items('faq', calTextPairFrom),
);

Map<String, dynamic> calGuideTo(CalGuide v) => {
  'skillId': v.skillId,
  'title': v.title,
  'intro': v.intro,
  'overview': [for (final e in v.overview) calTextPairTo(e)],
  'readiness': [for (final e in v.readiness) calReadinessItemTo(e)],
  'readinessNote': v.readinessNote,
  'ladder': [for (final e in v.ladder) calGuideStageTo(e)],
  'ladderNote': v.ladderNote,
  'microcycle': [for (final e in v.microcycle) calGuideSessionTo(e)],
  'wave': [for (final e in v.wave) calGuideWeekTo(e)],
  'waveNote': v.waveNote,
  'support': [for (final e in v.support) calGuideRowTo(e)],
  'troubleshooting': [for (final e in v.troubleshooting) calGuideRowTo(e)],
  'safety': v.safety,
  'faq': [for (final e in v.faq) calTextPairTo(e)],
};

CalTextPair calTextPairFrom(ContentReader r) =>
    CalTextPair(r.text('title'), r.text('text'));

Map<String, dynamic> calTextPairTo(CalTextPair v) => {
  'title': v.title,
  'text': v.text,
};

CalLadderStep calLadderStepFrom(ContentReader r) => CalLadderStep(
  ladderId: r.text('ladderId'),
  track: r.text('track'),
  step: r.whole('step'),
  exercise: r.text('exercise'),
  target: r.text('target'),
  advanceWhen: r.text('advanceWhen'),
  regressIf: r.text('regressIf'),
  cues: r.text('cues'),
  levels: r.text('levels'),
  source: r.text('source'),
);

Map<String, dynamic> calLadderStepTo(CalLadderStep v) => {
  'ladderId': v.ladderId,
  'track': v.track,
  'step': v.step,
  'exercise': v.exercise,
  'target': v.target,
  'advanceWhen': v.advanceWhen,
  'regressIf': v.regressIf,
  'cues': v.cues,
  'levels': v.levels,
  'source': v.source,
};

CalAdaptation calAdaptationFrom(ContentReader r) => CalAdaptation(
  situation: r.text('situation'),
  risk: r.text('risk'),
  adaptation: r.text('adaptation'),
  altGate: r.text('altGate'),
  affects: r.text('affects'),
);

Map<String, dynamic> calAdaptationTo(CalAdaptation v) => {
  'situation': v.situation,
  'risk': v.risk,
  'adaptation': v.adaptation,
  'altGate': v.altGate,
  'affects': v.affects,
};

CalAerobicTarget calAerobicTargetFrom(ContentReader r) => CalAerobicTarget(
  level: r.text('level'),
  zoneTwo: r.text('zoneTwo'),
  intervals: r.text('intervals'),
  notes: r.text('notes'),
);

Map<String, dynamic> calAerobicTargetTo(CalAerobicTarget v) => {
  'level': v.level,
  'zoneTwo': v.zoneTwo,
  'intervals': v.intervals,
  'notes': v.notes,
};

CalMobilityTarget calMobilityTargetFrom(ContentReader r) => CalMobilityTarget(
  need: r.text('need'),
  target: r.text('target'),
  test: r.text('test'),
  drills: r.text('drills'),
);

Map<String, dynamic> calMobilityTargetTo(CalMobilityTarget v) => {
  'need': v.need,
  'target': v.target,
  'test': v.test,
  'drills': v.drills,
};

YogaModification yogaModificationFrom(ContentReader r) => YogaModification(
  r.text('text'),
  caution: r.choiceOrNull('caution', YogaCaution.values),
);

Map<String, dynamic> yogaModificationTo(YogaModification v) => {
  'text': v.text,
  'caution': v.caution?.name,
};

YogaPosture yogaPostureFrom(ContentReader r) => YogaPosture(
  id: r.text('id'),
  name: r.text('name'),
  sanskritName: r.textOrNull('sanskritName'),
  family: r.choice('family', YogaFamily.values),
  summary: r.text('summary'),
  goal: r.text('goal'),
  entrySteps: r.texts('entrySteps'),
  exitSteps: r.texts('exitSteps'),
  breathCues: r.texts('breathCues'),
  alignmentCues: r.texts('alignmentCues'),
  avoid: r.texts('avoid'),
  modifications: r.items('modifications', yogaModificationFrom),
  holdSeconds: r.whole('holdSeconds'),
  holdGuidance: r.text('holdGuidance'),
  imageUrl: r.text('imageUrl'),
  props: r.choices('props', YogaProp.values),
  cautions: r.choices('cautions', YogaCaution.values).toSet(),
  alternativeId: r.textOrNull('alternativeId'),
  isPerSide: r.flag('isPerSide'),
  isOptional: r.flag('isOptional'),
  met: r.number('met'),
  muscleShares: r.shares('muscleShares'),
);

Map<String, dynamic> yogaPostureTo(YogaPosture v) => {
  'id': v.id,
  'name': v.name,
  'sanskritName': v.sanskritName,
  'family': v.family.name,
  'summary': v.summary,
  'goal': v.goal,
  'entrySteps': v.entrySteps,
  'exitSteps': v.exitSteps,
  'breathCues': v.breathCues,
  'alignmentCues': v.alignmentCues,
  'avoid': v.avoid,
  'modifications': [for (final e in v.modifications) yogaModificationTo(e)],
  'holdSeconds': v.holdSeconds,
  'holdGuidance': v.holdGuidance,
  'imageUrl': v.imageUrl,
  'props': [for (final e in v.props) e.name],
  'cautions': [for (final e in v.cautions) e.name],
  'alternativeId': v.alternativeId,
  'isPerSide': v.isPerSide,
  'isOptional': v.isOptional,
  'met': v.met,
  'muscleShares': v.muscleShares,
};

YogaCourseWeek yogaCourseWeekFrom(ContentReader r) => YogaCourseWeek(
  number: r.whole('number'),
  title: r.text('title'),
  summary: r.text('summary'),
  sections: r.textsByChoice('sections', YogaClassSection.values),
  suryaRounds: r.whole('suryaRounds'),
);

Map<String, dynamic> yogaCourseWeekTo(YogaCourseWeek v) => {
  'number': v.number,
  'title': v.title,
  'summary': v.summary,
  'sections': {for (final e in v.sections.entries) e.key.name: e.value},
  'suryaRounds': v.suryaRounds,
};

SuryaNamaskarStep suryaNamaskarStepFrom(ContentReader r) => SuryaNamaskarStep(
  number: r.whole('number'),
  name: r.text('name'),
  sanskritName: r.textOrNull('sanskritName'),
  instruction: r.text('instruction'),
  isOptional: r.flag('isOptional'),
  cautions: r.choices('cautions', YogaCaution.values).toSet(),
);

Map<String, dynamic> suryaNamaskarStepTo(SuryaNamaskarStep v) => {
  'number': v.number,
  'name': v.name,
  'sanskritName': v.sanskritName,
  'instruction': v.instruction,
  'isOptional': v.isOptional,
  'cautions': [for (final e in v.cautions) e.name],
};
