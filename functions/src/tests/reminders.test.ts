import {strict as assert} from "node:assert";
import {describe, it} from "node:test";
import {
  insightMessageOf,
  waterMessageOf,
  workoutMessageOf,
  workoutMinuteOf,
} from "../helpers/daily.reminder.helper";
import {
  offsetsAtLocalTime,
  usesPushSlot,
} from "../helpers/notification.helper";
import {
  streakAlertOf,
  weeklySummaryOf,
} from "../scheduled/reminders.schedule";

const TODAY = "2026-12-13";

describe("streak alert push", () => {
  it("nudges a user with a live streak who has not scored today", () => {
    const message = streakAlertOf({
      uid: "u",
      today: TODAY,
      stats: {currentStreak: 5, today: "2026-12-12", todayScore: 70},
    });
    assert.equal(message?.title, "WAVE");
    assert.match(message?.body ?? "", /your 5-day streak is still waiting/);
  });

  it("stays quiet once today already has a score", () => {
    assert.equal(streakAlertOf({
      uid: "u",
      today: TODAY,
      stats: {currentStreak: 5, today: TODAY, todayScore: 40},
    }), null);
  });

  it("stays quiet with no streak to protect", () => {
    assert.equal(streakAlertOf({
      uid: "u",
      today: TODAY,
      stats: {currentStreak: 0, today: "2026-12-10"},
    }), null);
  });

  it("still nudges when stats rolled to today with a zero score", () => {
    const message = streakAlertOf({
      uid: "u",
      today: TODAY,
      stats: {currentStreak: 3, today: TODAY, todayScore: 0},
    });
    assert.notEqual(message, null);
  });
});

describe("weekly summary push", () => {
  it("reports the weekly average and streak for an active user", () => {
    const message = weeklySummaryOf({
      uid: "u",
      today: TODAY,
      stats: {weeklyAverage: 72, currentStreak: 4, today: "2026-12-12"},
    });
    assert.equal(message?.title, "WAVE");
    assert.match(message?.body ?? "", /averaged 72 on your FLOWW Score/);
    assert.match(message?.body ?? "", /4-day streak/);
  });

  it("skips users who were inactive all week", () => {
    assert.equal(weeklySummaryOf({
      uid: "u",
      today: TODAY,
      stats: {weeklyAverage: 72, currentStreak: 0, today: "2026-12-06"},
    }), null);
  });

  it("skips users with no average yet", () => {
    assert.equal(weeklySummaryOf({
      uid: "u",
      today: TODAY,
      stats: {weeklyAverage: 0, today: TODAY},
    }), null);
  });
});

describe("local send time", () => {
  it("targets IST at 8 PM when it is 14:30 UTC", () => {
    const now = new Date("2026-12-13T14:30:00Z");
    assert.ok(offsetsAtLocalTime(now, 20 * 60, 30).includes(330));
  });

  it("targets every zone exactly once across a day of half-hour runs", () => {
    const hits = new Map<number, number>();
    for (let slot = 0; slot < 48; slot++) {
      const now = new Date(Date.UTC(2026, 11, 13, 0, slot * 30));
      for (const offset of offsetsAtLocalTime(now, 19 * 60, 30)) {
        hits.set(offset, (hits.get(offset) ?? 0) + 1);
      }
    }
    assert.equal(hits.size, (26 * 60) / 15 + 1);
    assert.ok([...hits.values()].every((count) => count === 1));
  });
});

describe("water reminder push", () => {
  it("reports what was logged today and what is left", () => {
    const message = waterMessageOf(1250, 3000);
    assert.equal(message?.title, "1.2L of water so far today");
    assert.match(message?.body ?? "", /^1\.8L to go for your 3L goal/);
  });

  it("starts the day without a made up number", () => {
    assert.match(waterMessageOf(0, 2500)?.body ?? "", /goal is 2\.5L/);
  });

  it("stops once the goal is reached", () => {
    assert.equal(waterMessageOf(3000, 3000), null);
    assert.equal(waterMessageOf(0, 0), null);
  });
});

describe("workout reminder push", () => {
  const plan = {name: "Push Day", durationMinutes: 45, exercises: [{id: "a"}]};

  it("names the workout planned for today", () => {
    const message = workoutMessageOf(plan, false);
    assert.equal(message?.title, "Push Day is up today");
    assert.match(message?.body ?? "", /45 minutes/);
  });

  it("stays quiet when done, moved, resting or unplanned", () => {
    assert.equal(workoutMessageOf(plan, true), null);
    assert.equal(
      workoutMessageOf({...plan, rescheduledTo: "2026-12-15"}, false), null);
    assert.equal(workoutMessageOf({...plan, exercises: []}, false), null);
    assert.equal(workoutMessageOf(undefined, false), null);
  });

  it("follows the preferred time and defaults to the evening", () => {
    assert.equal(
      workoutMinuteOf({yogaDetails: {preferredPracticeTime: "Morning"}}), 450);
    assert.equal(workoutMinuteOf({
      calisthenicsDetails: {preferredWorkoutTime: "Afternoon"},
    }), 780);
    assert.equal(workoutMinuteOf({}), 1020);
    assert.equal(workoutMinuteOf(undefined), 1020);
  });
});

describe("daily insight push", () => {
  it("names yesterday's score and the lowest pillar", () => {
    const body = insightMessageOf(
      {score: 72, body: 80, fuel: 54, balance: 70, hasScore: true})?.body;
    assert.match(body ?? "", /scored 72 yesterday\. Fuel was lowest at 54/);
  });

  it("stays quiet without a score", () => {
    assert.equal(insightMessageOf(undefined), null);
    assert.equal(insightMessageOf({score: 0, hasScore: false}), null);
  });
});

describe("push cap", () => {
  it("covers WAVE messages but not reminders the user switched on", () => {
    assert.equal(usesPushSlot("wave_insights"), true);
    assert.equal(usesPushSlot("streak_alerts"), true);
    assert.equal(usesPushSlot("water_reminder"), false);
    assert.equal(usesPushSlot("workout_reminder"), false);
  });
});
