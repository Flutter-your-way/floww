import {strict as assert} from "node:assert";
import {describe, it} from "node:test";
import {
  goalFactorOf,
  nutritionTargetsOf,
} from "../helpers/nutrition.goal.helper";
import {
  applyTargetEdits,
  baselineBlueprintOf,
} from "../helpers/onboarding.blueprint.helper";
import {startingPointOf} from "../helpers/onboarding.start.helper";

const NOW = new Date("2026-12-08T08:00:00.000Z");

const riya = {
  profile: {
    name: "Riya",
    dateOfBirth: "1996-04-10T00:00:00.000",
    biologicalSex: "Female",
    heightCm: 162,
    weightKg: 60,
  },
  goalsActivity: {
    primaryGoal: "Maintain",
    activityLevel: "Lightly Active",
    sleepTime: "00:40",
    wakeTime: "07:00",
    recentTraining: "1–4 days",
    sport: "No",
    sportDays: [],
  },
  healthDiet: {eatingNow: "Mostly okay", healthCheck: {}},
  trainingSetup: {
    trainingType: "Gym",
    trainingDays: ["Monday", "Wednesday", "Friday"],
    sessionMinutes: 60,
  },
  floState: {
    morningEnergy: "Average",
    stressLevel: "High",
    sleepQuality: "Fair",
  },
};

const male = (goal: string, extra: Record<string, unknown> = {}) => ({
  profile: {
    dateOfBirth: "1996-01-01T00:00:00.000",
    biologicalSex: "Male",
    heightCm: 175,
    weightKg: 75,
  },
  goalsActivity: {primaryGoal: goal, activityLevel: "Very Active"},
  healthDiet: {healthCheck: {}},
  trainingSetup: {},
  ...extra,
});

describe("starting point (ONB-5)", () => {
  it("O17: Riya starts at 60 with week 1 at 70%", () => {
    const start = startingPointOf(riya);
    assert.equal(start.body, 50);
    assert.equal(start.fuel, 70);
    assert.equal(start.balance, 71);
    assert.equal(start.score, 60);
    assert.equal(start.scoreDose, 0.8);
    assert.equal(start.week1Dose, 0.7);
    assert.equal(start.foundationBlock, false);
  });

  it("a score under 45 starts a foundation block at 60%", () => {
    const start = startingPointOf({
      ...riya,
      healthDiet: {eatingNow: "I often skip meals or eat very little"},
      floState: {
        morningEnergy: "Very Low",
        stressLevel: "Very High",
        sleepQuality: "Poor",
      },
      goalsActivity: {...riya.goalsActivity, sleepTime: "03:00"},
    });
    assert.ok(start.score < 45);
    assert.equal(start.foundationBlock, true);
    assert.equal(start.week1Dose, 0.6);
  });

  it("0 days trained in 4 weeks caps week 1 at 60%", () => {
    const start = startingPointOf({
      ...riya,
      goalsActivity: {...riya.goalsActivity, recentTraining: "0 days"},
    });
    assert.equal(start.week1Dose, 0.6);
  });

  it("14+ days of Health history replace the Body answers", () => {
    const start = startingPointOf(riya, 85);
    assert.equal(start.body, 85);
    assert.equal(start.bodyFromHistory, true);
  });

  it("the blueprint shows the starting score, not an AI number", () => {
    const blueprint = baselineBlueprintOf(riya);
    assert.equal(blueprint.flowScore, 60);
    assert.equal(blueprint.startingPoint.week1Dose, 0.7);
  });
});

describe("targets (ONB-6)", () => {
  it("O25: gain muscle at IA is maintenance +5%", () => {
    const factor = goalFactorOf(
      male("Gain Muscle", {trainingSetup: {provisionalLevel: "IA"}}), NOW);
    assert.equal(factor, 1.05);
    assert.equal(goalFactorOf(male("Gain Muscle"), NOW), 1.1);
    assert.equal(goalFactorOf(male("Recomposition"), NOW), 0.9);
  });

  it("O25: protein 1.6 g/kg outside a deficit", () => {
    const targets = nutritionTargetsOf(male("Gain Muscle"), NOW);
    assert.equal(targets.proteinG, Math.round(75 * 1.6));
  });

  it("protein 2.0 g/kg in a deficit", () => {
    const targets = nutritionTargetsOf(male("Lose Fat"), NOW);
    assert.equal(targets.proteinG, Math.round(75 * 2.0));
  });

  it("O23: kidney disease caps protein at 0.8 g/kg and deficit at 10%", () => {
    const details = male("Lose Fat", {
      healthDiet: {
        healthConditions: ["Kidney disease"],
        healthCheck: {parq_chronic: "Yes"},
      },
    });
    const plain = nutritionTargetsOf(male("Maintain"), NOW);
    const targets = nutritionTargetsOf(details, NOW);
    assert.equal(targets.proteinG, Math.round(75 * 0.8));
    assert.ok(targets.calories >= Math.round(plain.calories * 0.9) - 1);
  });

  it("O24: pregnancy means no deficit", () => {
    const details = male("Lose Fat", {
      healthDiet: {healthCheck: {parq_pregnant: "Yes"}},
    });
    const plain = nutritionTargetsOf(male("Maintain"), NOW);
    assert.equal(nutritionTargetsOf(details, NOW).calories, plain.calories);
  });

  it("skipping meals keeps maintenance for 2 weeks (ONB-4.13)", () => {
    const details = male("Lose Fat", {
      healthDiet: {
        eatingNow: "I often skip meals or eat very little",
        healthCheck: {},
      },
      completedAt: "2026-12-01T08:00:00.000Z",
    });
    assert.equal(goalFactorOf(details, NOW), 1);
    const later = new Date("2026-12-20T08:00:00.000Z");
    assert.equal(goalFactorOf(details, later), 0.8);
  });

  it("water is 35 ml/kg kept within 2–4 L", () => {
    const light = male("Maintain", {
      profile: {...male("Maintain").profile, weightKg: 45},
    });
    assert.equal(nutritionTargetsOf(light, NOW).waterMl, 2000);
  });

  it("blueprint edits are clamped to the safe ranges", () => {
    const blueprint = baselineBlueprintOf(riya);
    const targets = nutritionTargetsOf(riya, NOW);
    const edited = applyTargetEdits(riya, blueprint, targets, {
      sleepHours: 12,
      stepsTarget: 30000,
      waterMl: 500,
    });
    assert.equal(edited.sleepHours, 9);
    assert.equal(edited.stepsTarget, 12000);
    assert.equal(edited.waterMl, 2000);
  });
});
