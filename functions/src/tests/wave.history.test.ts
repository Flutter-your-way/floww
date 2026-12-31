import assert from "node:assert/strict";
import {describe, it} from "node:test";
import {MAX_WAVE_HISTORY_LIFTS} from "../constants/ai.constants";
import {
  WaveHistoryRecords,
  buildWaveHistory,
} from "../helpers/wave.history.helper";
import {clockOf} from "../helpers/user.clock.helper";

const clock = clockOf({});
const daysAgo = (days: number): string =>
  new Date(Date.now() - days * 86_400_000).toISOString();

const entryOf = (name: string, section = "main-exercises") => ({
  exerciseId: name.toLowerCase().replace(/ /g, "-"),
  name,
  section,
  targetSets: 1,
  targetReps: 8,
  sets: [{reps: 8, weightKg: 60, type: "working", isDone: true}],
});

const sessionOf = (days: number, exercises: object[]) => ({
  id: `session-${days}`,
  name: "Session",
  status: "completed",
  date: daysAgo(days),
  startedAt: daysAgo(days),
  completedAt: daysAgo(days),
  totalSets: exercises.length,
  exercises,
});

const recordsOf = (sessions: object[]): WaveHistoryRecords => ({
  flows: [],
  health: [],
  sessions,
  plans: [],
  foods: [],
  waters: [],
  weights: [],
});

describe("recent lifts sent to WAVE", () => {
  const others = Array.from({length: MAX_WAVE_HISTORY_LIFTS + 5}, (_, index) =>
    entryOf(`Movement ${String.fromCharCode(65 + index)}x`));
  const history = (talk: string) => buildWaveHistory(recordsOf([
    sessionOf(1, others),
    sessionOf(2, [entryOf("Barbell bench press")]),
  ]), clock, talk);

  it("always include the lift they ask about", () => {
    assert.doesNotMatch(history("how was my sleep"), /Barbell bench press/);
    assert.match(history("what weight for bench press next time?"),
      /- Barbell bench press: 60kg x 8/);
  });

  it("say when older lifts are left out", () => {
    assert.match(history(""), /older lifts are left out/);
    const short = buildWaveHistory(
      recordsOf([sessionOf(1, [entryOf("Barbell row")])]), clock);
    assert.match(short, /- Barbell row: 60kg x 8/);
    assert.doesNotMatch(short, /older lifts are left out/);
  });

  it("do not spend the list on warm-ups", () => {
    const text = buildWaveHistory(recordsOf([sessionOf(1, [
      entryOf("Arm circles", "warm-up"),
      entryOf("Barbell row"),
    ])]), clock);
    assert.match(text, /Barbell row/);
    assert.doesNotMatch(text, /Arm circles/);
  });
});
