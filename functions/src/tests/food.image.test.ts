import {strict as assert} from "node:assert";
import {describe, it} from "node:test";
import {foodImageOf} from "../helpers/food.image.helper";

const thumb = (name: string) =>
  ({source: `https://upload.wikimedia.org/${name}.jpg?utm=1`});

describe("food image selection", () => {
  it("skips a page about a person and takes the next food page", () => {
    const url = foodImageOf([
      {index: 1, description: "Indian actor and model", thumbnail: thumb("a")},
      {index: 2, description: "Breakfast cereal dish", thumbnail: thumb("b")},
    ]);
    assert.equal(url, "https://upload.wikimedia.org/b.jpg");
  });

  it("follows search order, not object order", () => {
    const url = foodImageOf([
      {index: 3, description: "Lentil dish", thumbnail: thumb("late")},
      {index: 1, description: "Steamed rice cake", thumbnail: thumb("first")},
    ]);
    assert.equal(url, "https://upload.wikimedia.org/first.jpg");
  });

  it("skips pages without a thumbnail", () => {
    const url = foodImageOf([
      {index: 1, description: "Dish"},
      {index: 2, thumbnail: thumb("second")},
    ]);
    assert.equal(url, "https://upload.wikimedia.org/second.jpg");
  });

  it("returns null when only non-food pages have images", () => {
    const url = foodImageOf([
      {index: 1, description: "2019 Hindi film", thumbnail: thumb("film")},
      {index: 2, description: "Indian cricketer", thumbnail: thumb("player")},
    ]);
    assert.equal(url, null);
  });
});
