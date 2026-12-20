import {strict as assert} from "node:assert";
import {describe, it} from "node:test";
import {
  hasMicros,
  microsRequestOf,
  scaleMicros,
} from "../helpers/food.micros.helper";
import {FoodMicros} from "../models/food.model";

const logOf = (overrides: Record<string, unknown> = {}) => ({
  name: "Brown Rice",
  source: "manual",
  servingDescription: "200 g",
  servingWeightG: 200,
  nutrition: {
    macros: {calories: 222, proteinG: 5.2, carbsG: 46, fatG: 1.8},
    vitamins: {vitaminCMg: 0},
    minerals: {sodiumMg: 10, potassiumMg: 0},
  },
  ...overrides,
});

describe("food log micronutrients", () => {
  it("does not count sodium alone as micronutrient data", () => {
    assert.equal(hasMicros(logOf()), false);
  });

  it("asks per 100 g so portions of a food share one estimate", () => {
    const request = microsRequestOf(logOf());
    assert.equal(request?.factor, 2);
    assert.equal(request?.input.amount, "100 g");
    assert.equal(request?.input.calories, 111);
  });

  it("uses the serving when the food has no weight", () => {
    const request = microsRequestOf(
      logOf({servingWeightG: 0, servingDescription: "1 bowl"}));
    assert.equal(request?.factor, 1);
    assert.equal(request?.input.amount, "1 bowl");
  });

  it("stops once a log is filled, so the trigger cannot loop", () => {
    const filled = logOf({nutrition: {
      ...logOf().nutrition, minerals: {sodiumMg: 10, potassiumMg: 86},
    }});
    assert.equal(microsRequestOf(filled), null);
  });

  it("skips quick entries, scans and deleted logs", () => {
    assert.equal(microsRequestOf(logOf({
      name: "Quick protein", servingWeightG: 0, servingDescription: "1 entry",
    })), null);
    assert.equal(microsRequestOf(logOf({source: "scan"})), null);
    assert.equal(microsRequestOf(undefined), null);
  });

  it("scales an estimate to the logged portion", () => {
    const micros = {
      vitamins: {vitaminB1Mg: 0.178},
      minerals: {potassiumMg: 86},
    } as unknown as FoodMicros;
    assert.deepEqual(scaleMicros(micros, 2), {
      vitamins: {vitaminB1Mg: 0.356},
      minerals: {potassiumMg: 172},
    });
  });
});
