import {strict as assert} from "node:assert";
import {describe, it} from "node:test";
import {addDaysToKey} from "../common/utils";
import {calcLogOf, driversOf} from "../helpers/floww.calc.log.helper";
import {
  FlowwInputs,
  HealthDay,
  RULES,
  resolveFloww,
  sessionLoadOf,
  strainOf,
} from "../helpers/floww.engine.helper";
import {
  ADAPT_RULES,
  EMPTY_ADAPT,
  NutritionReviewInput,
  WeightPoint,
  adaptiveEstimateOf,
  reviewNutrition,
} from "../helpers/nutrition.adapt.helper";
import {MAX_PUSHES_PER_DAY, hasPushSlot} from "../helpers/notification.helper";

const TODAY = "2026-12-10";
const NOW = Date.parse("2026-12-10T18:00:00.000Z");

const healthOf = (overrides: Partial<HealthDay> = {}): HealthDay => ({
  date: TODAY,
  steps: 6000,
  sleepMinutes: 450,
  hrvMs: null,
  restingHeartRate: null,
  workoutMinutes: 0,
  workoutTrimp: null,
  syncedAtMs: NOW,
  hasData: true,
  checkIn: null,
  ...overrides,
});

const inputsOf = (overrides: Partial<FlowwInputs> = {}): FlowwInputs => ({
  today: TODAY,
  nowMs: NOW,
  health: [healthOf()],
  foodDays: [],
  waterMl: 0,
  calorieTarget: 2400,
  proteinTarget: 140,
  waterTargetMl: 2500,
  sleepNeedHours: null,
  stepsTarget: null,
  sessions: [],
  plannedMinutes: 70,
  planDailyLoad: null,
  memberSince: null,
  recentStates: [],
  wakeState: null,
  ...overrides,
});

describe("WAVE-6.3 session load", () => {
  it("is minutes × effort with a tapped RPE", () => {
    assert.equal(sessionLoadOf({date: TODAY, minutes: 60, creditShare: 1,
      rpe: 8}), 480);
  });

  it("falls back to effort 6 without a tap", () => {
    assert.equal(sessionLoadOf({date: TODAY, minutes: 60, creditShare: 1}),
      60 * RULES.effort);
  });
});

describe("WAVE-6.2 HR TRIMP strain", () => {
  it("a 90-min football TRIMP against a 70-min plan ends training", () => {
    const strain = strainOf(inputsOf({
      health: [healthOf({workoutMinutes: 90, workoutTrimp: 480})],
    }));
    assert.ok((strain.ratio ?? 0) > RULES.strainHeavy);
    assert.equal(strain.debit, RULES.trainingDoneDebit);
  });

  it("a light TRIMP stays under the first tier", () => {
    const strain = strainOf(inputsOf({
      health: [healthOf({workoutMinutes: 20, workoutTrimp: 20})],
    }));
    assert.equal(strain.debit, 0);
  });
});

describe("WAVE-17.5 calculation log", () => {
  it("keeps the top two drivers, biggest first", () => {
    const day = resolveFloww(inputsOf({
      health: [healthOf({workoutMinutes: 90, workoutTrimp: 480})],
    }));
    const drivers = driversOf(day);
    assert.ok(drivers.length <= 2);
    for (let index = 1; index < drivers.length; index++) {
      assert.ok(drivers[index - 1].cost >= drivers[index].cost);
    }
    assert.equal(drivers[0].kind, "strain");
  });

  it("stores the engine version, inputs and session effort", () => {
    const inputs = inputsOf({
      sessions: [{date: TODAY, minutes: 45.4, creditShare: 1, rpe: 7}],
    });
    const log = calcLogOf(inputs, resolveFloww(inputs), new Date(NOW));
    assert.equal(log.version, RULES.version);
    assert.equal(log.day, TODAY);
    const stored = log.inputs as {sessions: {minutes: number; rpe: number}[]};
    assert.deepEqual(stored.sessions, [{minutes: 45, rpe: 7}]);
  });
});

describe("WAVE-10.2 push cap", () => {
  it("allows two pushes a day, then holds the rest in the app", () => {
    assert.equal(MAX_PUSHES_PER_DAY, 2);
    assert.equal(hasPushSlot(0), true);
    assert.equal(hasPushSlot(1), true);
    assert.equal(hasPushSlot(2), false);
  });
});

const intakeFor = (days: number, kcal: number): Record<string, number> =>
  Object.fromEntries(Array.from({length: days},
    (_, index) => [addDaysToKey(TODAY, -index), kcal]));

const weighIns = (perDay: (index: number) => number): WeightPoint[] =>
  Array.from({length: 21}, (_, index) => ({
    date: addDaysToKey(TODAY, -index),
    kg: perDay(index),
  }));

const reviewOf = (
  overrides: Partial<NutritionReviewInput> = {},
): NutritionReviewInput => ({
  today: TODAY,
  intake: intakeFor(14, 2500),
  weights: weighIns(() => 80),
  lowRecoveryDays: 0,
  floor: 1500,
  maintenance: 2600,
  inDeficit: false,
  adapt: EMPTY_ADAPT,
  ...overrides,
});

describe("WAVE-10.4 nutrition safeguards", () => {
  it("3 days under the floor → maintenance for 2 weeks", () => {
    const intake = {...intakeFor(14, 2000),
      [TODAY]: 1200,
      [addDaysToKey(TODAY, -1)]: 1100,
      [addDaysToKey(TODAY, -3)]: 1300};
    const review = reviewOf({intake, inDeficit: true});
    const result = reviewNutrition(review);
    assert.equal(result.adapt.holdReason, "underFloor");
    assert.equal(result.adapt.holdUntil,
      addDaysToKey(TODAY, ADAPT_RULES.holdDays));
    assert.ok(result.messages.length > 0);
  });

  it("low recovery 3 of 7 days in a deficit → diet break", () => {
    const result = reviewNutrition(reviewOf({
      inDeficit: true,
      lowRecoveryDays: 3,
    }));
    assert.equal(result.adapt.holdReason, "dietBreak");
  });

  it(">1% loss two weeks running → calories +10%", () => {
    const result = reviewNutrition(reviewOf({
      inDeficit: true,
      weights: weighIns((index) =>
        index < 7 ? 77 : index < 14 ? 78.5 : 80),
    }));
    assert.equal(result.adapt.boost, 1.1);
    assert.equal(result.adapt.boostedOn, TODAY);
  });

  it("12 weeks in a deficit → offers a break once", () => {
    const result = reviewNutrition(reviewOf({
      inDeficit: true,
      adapt: {...EMPTY_ADAPT, deficitSince: addDaysToKey(TODAY, -84)},
    }));
    assert.equal(result.adapt.breakOfferedOn, TODAY);
  });
});

describe("WAVE-10.5 adaptive maintenance", () => {
  it("estimate = intake − weekly change × 7700 ÷ 7", () => {
    const estimate = adaptiveEstimateOf(reviewOf({
      weights: weighIns((index) => index < 7 ? 79.5 : 80),
    }));
    assert.equal(estimate, 3050);
  });

  it("needs 80% of days logged", () => {
    assert.equal(adaptiveEstimateOf(reviewOf({intake: intakeFor(10, 2500)})),
      null);
  });

  it("moves at most 150 kcal per review and never below the floor", () => {
    const up = reviewNutrition(reviewOf({
      weights: weighIns((index) => index < 7 ? 79.5 : 80),
    }));
    assert.equal(up.adapt.maintenanceKcal, 2750);
    const down = reviewNutrition(reviewOf({
      intake: intakeFor(14, 1000),
      maintenance: 1550,
      floor: 1500,
    }));
    assert.equal(down.adapt.maintenanceKcal, 1500);
  });
});
