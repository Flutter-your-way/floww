import assert from "node:assert/strict";
import {describe, it} from "node:test";
import {PREMIUM_ACCESS, FREE_ACCESS} from "../helpers/wave.access.helper";
import {sanitizeWaveAnswer} from "../helpers/wave.chat.helper";
import {
  UPDATE_APP_REPLY,
  answerForClient,
} from "../helpers/wave.client.helper";
import {waveChatValidator} from "../validators/wave.chat.validator";
import {WaveFacts, workoutStatusOf} from "../helpers/wave.facts.helper";
import {groundWaveActions} from "../helpers/wave.ground.helper";
import {WaveActionItem} from "../models/wave.model";
import {WaveProfile} from "../helpers/wave.digest.helper";
import {buildWaveContext} from "../prompts/wave.chat.prompt";
import {EMPTY_PLAN_REQUEST} from "../models/workout.plan.request.model";

const itemOf = (patch: Partial<WaveActionItem>): WaveActionItem => ({
  action: "none",
  target: "",
  replacement: "",
  value: 0,
  weightKg: 0,
  servings: 0,
  meal: "auto",
  date: "",
  intensity: "none",
  mode: "none",
  reminder: "none",
  enabled: false,
  screen: "none",
  targets: {waterLiters: 0, steps: 0, sleepHours: 0},
  foodDraft: {
    name: "", serving: "", weightG: 0, calories: 0, proteinG: 0, carbsG: 0,
    fatG: 0, fiberG: 0, sugarG: 0, sodiumMg: 0, waterMl: 0,
  },
  habitDraft: {title: "", target: 0, metric: "minutes"},
  exercises: [],
  planRequest: EMPTY_PLAN_REQUEST,
  ...patch,
});

const actionsOf = (...items: Partial<WaveActionItem>[]) => sanitizeWaveAnswer({
  chunks: ["Done."],
  card: "none",
  injuryArea: "none",
  actions: items.map(itemOf),
  memory: {remember: [], forget: []},
}).actions;

const facts = {
  habits: [{title: "Read", done: false, due: true, progress: "0/20 minutes"}],
  knownFoods: [],
  loggedFoods: [],
  workoutStatus: "no session planned",
} as unknown as WaveFacts;

describe("WAVE chat actions", () => {
  it("logs an activity with only a name and minutes", () => {
    const [action] = actionsOf(
      {action: "logWorkout", target: "Football", value: 60});
    assert.equal(action.target, "Football");
    assert.equal(action.value, 60);
  });

  it("cleans the exercises of a logged workout", () => {
    const [action] = actionsOf({action: "logWorkout", exercises: [
      {name: " Bench Press ", sets: 0, reps: 8, seconds: 0, weightKg: 60},
      {name: "", sets: 3, reps: 8, seconds: 0, weightKg: 0},
    ]});
    assert.deepEqual(action.exercises, [
      {name: "Bench Press", sets: 1, reps: 8, seconds: 0, weightKg: 60},
    ]);
  });

  it("saves a weigh-in from either weight field", () => {
    const weighIns = actionsOf(
      {action: "logWeight", value: 81.6},
      {action: "logWeight", weightKg: 81.6},
      {action: "logWeight"},
    );
    assert.deepEqual(weighIns.map((item) => item.value), [81.6, 81.6]);
  });

  it("drops an activity without a duration", () => {
    assert.deepEqual(actionsOf({action: "logWorkout", target: "Run"}), []);
  });

  it("keeps undo with and without a target", () => {
    assert.equal(actionsOf({action: "undoLast"}).length, 1);
    assert.equal(
      actionsOf({action: "undoLast", target: "water"})[0].target, "water");
  });

  it("logs part of a known habit and rejects an unknown one", () => {
    const grounded = groundWaveActions(actionsOf(
      {action: "logHabit", target: "Read", value: 10},
      {action: "logHabit", target: "Piano", value: 10},
    ), facts, FREE_ACCESS);
    assert.deepEqual(grounded.actions.map((item) => item.target), ["Read"]);
    assert.equal(grounded.rejected[0].reason, "notFound");
  });

  it("keeps the habit's own name when only its target changes", () => {
    const morning = {
      ...facts,
      habits: [{title: "Morning stretch", done: false, due: true,
        progress: "0/10 minutes"}],
    } as unknown as WaveFacts;
    const edit = (title: string, target: number) => actionsOf({
      action: "editHabit",
      target: "stretch",
      habitDraft: {title, target, metric: "minutes"},
    });
    const [kept] =
      groundWaveActions(edit("", 20), morning, FREE_ACCESS).actions;
    assert.deepEqual(kept.habitDraft,
      {title: "Morning stretch", target: 20, metric: "minutes"});
    const [renamed] =
      groundWaveActions(edit("Yoga flow", 0), morning, FREE_ACCESS).actions;
    assert.equal(renamed.habitDraft.title, "Yoga flow");
    assert.deepEqual(edit("", 0), []);
  });

  it("starts, logs and finishes a planned workout in one message", () => {
    const planned = {
      ...facts,
      workoutStatus: "planned, not started",
      planExercises: ["Barbell back squat"],
      activeExercises: [],
    } as unknown as WaveFacts;
    const finish = {action: "completeWorkout"} as const;
    const grounded = groundWaveActions(actionsOf(
      {action: "startWorkout"},
      {action: "logSet", target: "back squat", value: 5, weightKg: 80},
      finish,
    ), planned, FREE_ACCESS);
    assert.equal(grounded.actions.length, 3);
    assert.deepEqual(grounded.rejected, []);
    assert.equal(
      groundWaveActions(actionsOf(finish), planned, FREE_ACCESS)
        .rejected[0].reason, "notAvailable");
  });

  it("never claims a save the older app cannot make", () => {
    const answer = sanitizeWaveAnswer({
      chunks: ["Logged both."],
      card: "none",
      injuryArea: "none",
      actions: [
        itemOf({action: "logWater", value: 500}),
        itemOf({action: "logWorkout", target: "Football", value: 60}),
      ],
      memory: {remember: [], forget: []},
    });
    const old = waveChatValidator.parse({message: "hi"}).clientVersion;
    const legacy = answerForClient(answer, old);
    assert.deepEqual(legacy.actions.map((item) => item.action), ["logWater"]);
    assert.deepEqual(legacy.chunks, [UPDATE_APP_REPLY]);
    assert.equal(legacy.reply, UPDATE_APP_REPLY);
    assert.deepEqual(answerForClient(answer, 2), answer);
  });

  it("tells an older app about no equipment in words it knows", () => {
    const answer = sanitizeWaveAnswer({
      chunks: ["Building it."],
      card: "none",
      injuryArea: "none",
      actions: [itemOf({
        action: "regeneratePlan",
        planRequest: {
          ...EMPTY_PLAN_REQUEST,
          trainingType: "Calisthenics",
          equipment: "None",
        },
      })],
      memory: {remember: [], forget: []},
    });
    const equipmentFor = (version: number) =>
      answerForClient(answer, version).actions[0].planRequest.equipment;
    assert.equal(equipmentFor(1), "Home Gym");
    assert.equal(equipmentFor(2), "Home Gym");
    assert.equal(equipmentFor(3), "None");
  });

  it("shows the pain card whenever a sore area is named", () => {
    const answerOf = (injuryArea: "none" | "shoulders") => sanitizeWaveAnswer({
      chunks: ["Skip overhead pressing today."],
      card: "none",
      injuryArea,
      actions: [],
      memory: {remember: [], forget: []},
    });
    assert.equal(answerOf("shoulders").card, "injurySwap");
    assert.equal(answerOf("shoulders").injuryArea, "shoulders");
    assert.equal(answerOf("none").card, "none");
  });

  it("explains undo to each app version", () => {
    const contextFor = (version?: number) => buildWaveContext(
      {digest: "Goal: Strength"} as WaveProfile,
      PREMIUM_ACCESS, undefined, "", undefined, version);
    assert.match(contextFor(1), /older version of the app/);
    assert.match(contextFor(2), /one change per undoLast item/);
    assert.doesNotMatch(contextFor(3), /APP VERSION/);
    assert.doesNotMatch(contextFor(), /APP VERSION/);
  });

  it("keeps today's plan open after training outside it", () => {
    const football = {status: "completed", source: "manual"};
    const planned = {status: "completed"};
    assert.equal(
      workoutStatusOf([football], ["Bench"], false), "planned, not started");
    assert.equal(workoutStatusOf([football], [], false), "completed today");
    assert.equal(
      workoutStatusOf([football, planned], ["Bench"], false),
      "completed today");
  });

  it("lets everyone log and undo, and only Premium change the plan", () => {
    const items = actionsOf(
      {action: "undoLast"},
      {action: "logWorkout", target: "Run", value: 30},
      {action: "regeneratePlan"},
    );
    assert.equal(
      groundWaveActions(items, facts, FREE_ACCESS).actions.length, 2);
    assert.equal(
      groundWaveActions(items, facts, PREMIUM_ACCESS).actions.length, 3);
  });
});
