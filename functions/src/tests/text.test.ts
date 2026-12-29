import {strict as assert} from "node:assert";
import {describe, it} from "node:test";
import {withoutDashes} from "../common/text";

describe("withoutDashes", () => {
  it("turns em dashes into commas", () => {
    assert.equal(withoutDashes("Good work — rest."), "Good work, rest.");
    assert.equal(withoutDashes("Stay soft—always."), "Stay soft, always.");
  });

  it("keeps number ranges readable", () => {
    assert.equal(withoutDashes("Do 8–12 reps"), "Do 8–12 reps");
    assert.equal(withoutDashes("Do 8—12 reps"), "Do 8-12 reps");
  });

  it("keeps line breaks and turns leading dashes into bullets", () => {
    assert.equal(withoutDashes("Today:\n— Squat\n— Row"),
      "Today:\n- Squat\n- Row");
  });

  it("catches every way an em dash can be written", () => {
    for (const dash of ["—", "―", "&mdash;", "&#8212;", "&#x2014;", "--"]) {
      assert.equal(withoutDashes(`Good work ${dash} rest.`),
        "Good work, rest.");
      assert.equal(withoutDashes(`Stay soft${dash}always.`),
        "Stay soft, always.");
    }
  });

  it("leaves plain text alone", () => {
    assert.equal(withoutDashes("Push-ups, then rest."), "Push-ups, then rest.");
  });
});
