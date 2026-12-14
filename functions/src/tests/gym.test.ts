import {strict as assert} from "node:assert";
import {describe, it} from "node:test";
import {
  GYM_PROGRAMS,
  gymCourseOf,
  gymProgramIdFor,
} from "../constants/gym.constants";
import {
  CatalogExercise,
  planProfileOf,
} from "../helpers/workout.plan.profile.helper";
import {draftOf, standardProgramOf} from "../helpers/workout.plan.helper";

const gymAnswers = (gymDetails: Record<string, unknown>) => ({
  profile: {name: "Sam"},
  trainingSetup: {trainingType: "Gym"},
  gymDetails: {
    trainingDays: ["Monday", "Tuesday", "Thursday", "Friday"],
    workoutDuration: "75 min",
    equipment: "Full Gym",
    preferredSplit: "Recommended",
    ...gymDetails,
  },
});

const catalog: CatalogExercise[] = GYM_PROGRAMS.flatMap((program) =>
  program.days.flatMap((day) => day.moves.map(([id]) => id)))
  .filter((id, index, all) => all.indexOf(id) === index)
  .map((id) => ({
    id,
    name: id,
    group: "other",
    equipment: "barbell",
    isTimed: false,
    defaultSets: 3,
    defaultReps: 8,
    defaultRestSeconds: 90,
    defaultRepsInReserve: 2,
    isCustom: false,
  }));

describe("gym pathways", () => {
  it("level + days picks the program (GB3)", () => {
    assert.equal(gymProgramIdFor("BI", 4, "Recommended"), "GBI-02");
    assert.equal(gymProgramIdFor("BI", 3, "Recommended"), "GBI-01");
    assert.equal(gymProgramIdFor("UB", 4, "Recommended"), "GUB-01");
    assert.equal(gymProgramIdFor("BG", 3, "Bro Split"), "GBG-02");
  });

  it("onboarding placed level becomes a gym course", () => {
    const profile = planProfileOf(gymAnswers({placedLevel: "BI"}));
    assert.equal(profile.gymLevel, "BI");
    assert.equal(profile.gymProgramId, "GBI-02");
    const program = standardProgramOf(profile, draftOf(profile, catalog));
    assert.equal(program.course, gymCourseOf("GBI-02"));
    assert.equal(program.lengthDays, 84);
    assert.equal(program.days.length, 4);
    assert.equal(program.days[0].name, "Upper A: Strength");
  });

  it("older answers fall back to the experience level", () => {
    const profile = planProfileOf(gymAnswers({
      experienceLevel: "Beginner",
      trainingDays: ["Monday", "Wednesday", "Friday"],
    }));
    assert.equal(profile.gymProgramId, "GBG-01");
  });

  it("extra days beyond the program are not lifting days", () => {
    const profile = planProfileOf(gymAnswers({
      placedLevel: "UB",
      trainingDays: ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"],
    }));
    assert.equal(profile.gymProgramId, "GUB-01");
    assert.equal(profile.weekdays.length, 3);
  });
});
