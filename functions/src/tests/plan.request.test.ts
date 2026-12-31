import {strict as assert} from "node:assert";
import {describe, it} from "node:test";
import {
  EMPTY_PLAN_REQUEST,
  PlanRequest,
  PlanRequestDay,
} from "../models/workout.plan.request.model";
import {planProfileOf} from "../helpers/workout.plan.profile.helper";
import {
  planChangesOf,
  sanitizePlanRequest,
  withPlanChanges,
} from "../helpers/workout.plan.request.helper";
import {
  generateWorkoutPlanValidator,
} from "../validators/workout.validator";
import {classifyWaveIntent} from "../helpers/wave.route.helper";

const details = {
  trainingSetup: {trainingType: "Gym", trainingDays: ["Monday"]},
  gymDetails: {
    placedLevel: "BI",
    trainingDays: ["Monday", "Wednesday", "Friday"],
    workoutDuration: "75 min",
    equipment: "Full Gym",
    preferredSplit: "Recommended",
  },
};

const requestOf = (values: Partial<PlanRequest>): PlanRequest =>
  ({...EMPTY_PLAN_REQUEST, ...values});

const dayOf = (
  weekday: number,
  focus: PlanRequestDay["focus"],
  values: Partial<PlanRequestDay> = {},
): PlanRequestDay =>
  ({weekday, focus, minutes: 0, onlyThese: false, exercises: [], ...values});

const profileFor = (values: Partial<PlanRequest>, base = details) =>
  planProfileOf(withPlanChanges(base,
    planChangesOf(base, requestOf(values))));

describe("plan requests from WAVE", () => {
  it("an empty request changes nothing", () => {
    assert.deepEqual(planChangesOf(details, EMPTY_PLAN_REQUEST), {});
  });

  it("four days moves to the four day program", () => {
    const profile = profileFor({daysPerWeek: 4});
    assert.equal(profile.weekdays.length, 4);
    assert.equal(profile.gymProgramId, "GBI-02");
  });

  it("a saved Full Body split does not block four days", () => {
    const base = {...details,
      gymDetails: {...details.gymDetails, preferredSplit: "Full Body"}};
    assert.equal(profileFor({daysPerWeek: 4}, base).weekdays.length, 4);
  });

  it("named weekdays are used exactly", () => {
    assert.deepEqual(profileFor({weekdays: [6, 2, 4]}).weekdays, [2, 4, 6]);
  });

  it("one named day keeps that day", () => {
    const days = profileFor({weekdays: [7]}).weekdays;
    assert.ok(days.includes(7));
    assert.equal(days.length, 2);
  });

  it("equipment and length reach the profile and keep the level", () => {
    const profile = profileFor({equipment: "Home Gym", sessionMinutes: 40});
    assert.equal(profile.equipmentLabel, "Home Gym");
    assert.equal(profile.sessionMinutes, 45);
    assert.equal(profile.gymLevel, "BI");
  });

  it("clamps what the model sends", () => {
    const clean = sanitizePlanRequest(requestOf({
      weekdays: [0, 3, 3, 9], sessionMinutes: 500, previewDays: 120,
      planDays: 900, sets: 40, startDate: "next monday",
      avoid: [" ", " barbell  squat "]}));
    assert.deepEqual(clean.weekdays, [3]);
    assert.equal(clean.sessionMinutes, 180);
    assert.equal(clean.previewDays, 90);
    assert.equal(clean.planDays, 365);
    assert.equal(clean.sets, 12);
    assert.equal(clean.startDate, "");
    assert.deepEqual(clean.avoid, ["barbell squat"]);
    assert.equal(sanitizePlanRequest(requestOf({planDays: 30})).planDays, 30);
  });

  it("keeps every day, focus and exercise that was asked for", () => {
    const request = requestOf({dayFocus: [
      dayOf(3, "Legs"),
      dayOf(1, "Chest", {minutes: 50, onlyThese: true, exercises: [
        {name: "Barbell bench press", sets: 5, reps: 5, seconds: 0,
          weightKg: 60}]}),
      dayOf(1, "Back"),
      dayOf(1, "Back"),
      dayOf(1, "Core"),
      dayOf(7, "Yoga"),
    ]});
    const clean = sanitizePlanRequest(request);
    assert.deepEqual(clean.dayFocus.map((day) => [day.weekday, day.focus]), [
      [1, "Chest"], [1, "Back"], [1, "Core"], [3, "Legs"], [7, "Yoga"],
    ]);
    assert.equal(clean.dayFocus[0].exercises[0].sets, 5);
    assert.equal(clean.dayFocus[0].onlyThese, true);
    assert.equal(clean.dayFocus[0].minutes, 50);
    assert.deepEqual(clean.weekdays, [1, 3, 7]);
    assert.deepEqual(planChangesOf(details, request).gymDetails.trainingDays,
      ["Monday", "Wednesday", "Sunday"]);
  });

  it("seven days are allowed", () => {
    const changes = planChangesOf(details, requestOf({daysPerWeek: 7}));
    assert.equal(
      (changes.trainingSetup.trainingDays as string[]).length, 7);
  });

  it("asking for a plan turns off running their own program", () => {
    const base = {...details,
      trainingSetup: {...details.trainingSetup, coachLed: true}};
    const changes = planChangesOf(base, EMPTY_PLAN_REQUEST);
    assert.equal(changes.trainingSetup.coachLed, false);
  });

  it("accepts a request from an app that sends no plan length", () => {
    const body = generateWorkoutPlanValidator.parse({request: {
      weekdays: [1], daysPerWeek: 1, sessionMinutes: 0, previewDays: 0,
      equipment: "keep", split: "keep",
      dayFocus: [{weekday: 1, focus: "Chest"}]}});
    assert.equal(body.request?.planDays, 0);
    assert.deepEqual(body.request?.dayFocus, [dayOf(1, "Chest")]);
  });

  it("no equipment is saved as a home setup", () => {
    assert.equal(planChangesOf(details, requestOf({equipment: "None"}))
      .gymDetails.equipment, "Home Gym");
  });

  it("a count over a period is not a weekly review", () => {
    for (const message of [
      "how many days have I practised this week?",
      "how much water did I drink this week",
      "when did I last train legs this month?",
      "did I train this week?",
      "how many workouts in the past 10 days?",
    ]) {
      assert.notEqual(classifyWaveIntent(message), "review", message);
    }
    for (const message of [
      "how was my week?",
      "analyze my week",
      "give me a recap of my past month",
      "am I improving compared to last week?",
      "how much have I improved this month?",
      "how is this week looking",
    ]) {
      assert.equal(classifyWaveIntent(message), "review", message);
    }
  });

  it("a yes after the recap is still a plan edit", () => {
    const recap = "Monday chest, Friday legs, 60 minutes. Shall I build it?";
    assert.equal(classifyWaveIntent("yes", recap), "planEdit");
    assert.equal(classifyWaveIntent("yes", "Did you sleep well?"), "chat");
  });

  it("routes plan requests, not diet plans", () => {
    assert.equal(classifyWaveIntent("build me a 4 day workout plan"),
      "planEdit");
    assert.notEqual(classifyWaveIntent("make me a diet plan"), "planEdit");
    for (const message of [
      "I want to train 6 days a week",
      "monday chest, tuesday back, friday legs",
      "add pull ups to my back day",
      "i want a 15 week plan, 6 days, push pull legs, 90 minutes each",
      "can you give me a bodyweight program for home?",
      "5 day bro split but my knees hurt",
      "advanced strength program 4 days 5x5 on everything",
      "a 3 month plan, no squats",
    ]) {
      assert.equal(classifyWaveIntent(message), "planEdit", message);
    }
    assert.equal(classifyWaveIntent("mon wed fri", "Which training days " +
      "suit you?"), "planEdit");
    assert.equal(classifyWaveIntent("add 500ml water"), "log");
    for (const message of [
      "i want a 7 day meal plan",
      "is push pull legs any good?",
      "what is today's workout?",
      "did 5 days of walking",
    ]) {
      assert.notEqual(classifyWaveIntent(message), "planEdit", message);
    }
  });
});
