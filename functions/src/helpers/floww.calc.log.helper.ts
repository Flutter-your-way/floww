import {FlowwDay, FlowwInputs, RULES, logOn} from "./floww.engine.helper";

export interface CalcDriver {
  kind: string;
  cost: number;
}

const BLOCKING_COST = 1000;
const TOP_DRIVERS = 2;

export const driversOf = (day: FlowwDay): CalcDriver[] => {
  const drivers: CalcDriver[] = [];
  const add = (kind: string, cost: number) => {
    if (cost > 0) drivers.push({kind, cost: Math.round(cost * 10) / 10});
  };
  if (day.hardStop) add("hardStop", BLOCKING_COST * 2);
  if (day.body.aboveNeck) add("illness", BLOCKING_COST);
  for (const signal of day.body.warnings) add(signal, BLOCKING_COST);
  if (day.body.score !== null) {
    add("body", RULES.bodyWeight * (100 - day.body.score));
  }
  if (day.fuel !== null) add("fuel", RULES.fuelWeight * (100 - day.fuel));
  if (day.balance !== null) {
    add("balance", RULES.balanceWeight * (100 - day.balance));
  }
  add("strain", day.strainDebit);
  return drivers.sort((a, b) => b.cost - a.cost).slice(0, TOP_DRIVERS);
};

export const calcLogOf = (
  inputs: FlowwInputs,
  day: FlowwDay,
  computedAt: Date,
): Record<string, unknown> => {
  const today = logOn(inputs.health, inputs.today);
  const food = inputs.foodDays.find((item) => item.date === inputs.today);
  return {
    day: inputs.today,
    computedAt: computedAt.toISOString(),
    version: RULES.version,
    inputs: {
      hrvMs: today?.hrvMs ?? null,
      restingHeartRate: today?.restingHeartRate ?? null,
      sleepMinutes: today?.sleepMinutes ?? 0,
      steps: today?.steps ?? 0,
      workoutMinutes: today?.workoutMinutes ?? 0,
      workoutTrimp: today?.workoutTrimp ?? null,
      checkIn: today?.checkIn ?? null,
      calories: food?.calories ?? 0,
      proteinG: food?.proteinG ?? 0,
      waterMl: inputs.waterMl,
      sessions: inputs.sessions
        .filter((session) => session.date === inputs.today)
        .map((session) => ({
          minutes: Math.round(session.minutes),
          rpe: session.rpe ?? null,
        })),
      recentStates: inputs.recentStates,
      wakeState: inputs.wakeState,
    },
    result: {
      score: day.score,
      state: day.state,
      confidence: day.confidence,
      body: day.body.score,
      fuel: day.fuel,
      balance: day.balance,
      strainDebit: day.strainDebit,
      strainRatio: day.strainRatio,
      loadRatio: day.loadRatio,
      caps: day.caps,
      hardStop: day.hardStop,
    },
    drivers: driversOf(day),
  };
};
