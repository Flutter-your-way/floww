import {strict as assert} from "node:assert";
import {describe, it} from "node:test";
import {
  dietPreferencesOf,
  recipeAllowed,
} from "../helpers/diet.plan.rules.helper";
import {PoolRecipe} from "../models/diet.plan.model";

const recipe = (title: string, text = title): PoolRecipe => ({
  id: title,
  title,
  calories: 500,
  proteinG: 30,
  carbsG: 50,
  fatG: 15,
  imageUrl: null,
  text,
});

describe("O16 nut allergy", () => {
  const preferences = dietPreferencesOf({
    preferredDiet: "No Preference",
    foodAllergies: ["Nuts"],
  });

  it("reads the onboarding answer", () => {
    assert.deepEqual(preferences.allergies, ["nuts"]);
  });

  it("never suggests a recipe with nuts", () => {
    for (const title of [
      "Peanut butter toast",
      "Almond granola bowl",
      "Chicken cashew stir-fry",
      "Pesto pasta with pine nuts",
      "Walnut brownies",
    ]) {
      assert.equal(recipeAllowed(recipe(title), preferences), false, title);
    }
    assert.equal(
      recipeAllowed(
        recipe("Chicken salad", "chicken, lettuce, toasted almonds"),
        preferences,
      ),
      false,
    );
  });

  it("keeps nut-free recipes, coconut and nutmeg included", () => {
    for (const title of [
      "Grilled chicken salad",
      "Coconut rice with lentils",
      "Pumpkin soup with nutmeg",
    ]) {
      assert.equal(recipeAllowed(recipe(title), preferences), true, title);
    }
  });
});
