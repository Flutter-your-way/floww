import {strict as assert} from "node:assert";
import {describe, it} from "node:test";
import {offsetsAtLocalTime} from "../helpers/notification.helper";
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
