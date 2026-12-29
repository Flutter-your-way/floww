import {strict as assert} from "node:assert";
import {describe, it} from "node:test";
import {
  MAX_DAILY_QUOTE_LENGTH,
  MIN_DAILY_QUOTE_LENGTH,
} from "../constants/ai.constants";
import {TRAINING_QUOTES} from "../constants/training.quotes";
import {dailyQuoteFor} from "../helpers/quote.helper";

describe("daily training quote", () => {
  it("names who said every quote", () => {
    for (const {text, author} of TRAINING_QUOTES) {
      assert.ok(author.trim().length > 0, text);
    }
  });

  it("keeps every quote short enough for the card and free of dashes", () => {
    for (const {text} of TRAINING_QUOTES) {
      assert.ok(text.length >= MIN_DAILY_QUOTE_LENGTH, text);
      assert.ok(text.length <= MAX_DAILY_QUOTE_LENGTH, text);
      assert.doesNotMatch(text, /[\u2013\u2014]/);
    }
  });

  it("never lists a quote twice", () => {
    const texts = TRAINING_QUOTES.map(({text}) => text.toLowerCase());
    assert.equal(new Set(texts).size, texts.length);
  });

  it("repeats nothing for 500 days, then starts the list again", () => {
    const start = Date.parse("2026-12-28");
    const dayAt = (index: number) =>
      new Date(start + index * 24 * 60 * 60 * 1000).toISOString().slice(0, 10);
    const cycle = Array.from({length: 500}, (_, index) =>
      dailyQuoteFor(dayAt(index)).text);
    assert.equal(TRAINING_QUOTES.length, 500);
    assert.equal(new Set(cycle).size, 500);
    assert.equal(dailyQuoteFor(dayAt(500)).text, cycle[0]);
  });

  it("returns the same quote all day", () => {
    assert.deepEqual(dailyQuoteFor("2026-12-28"), dailyQuoteFor("2026-12-28"));
  });

  it("changes the quote and the person every day, across new year", () => {
    const start = Date.parse("2026-12-28");
    const days = Array.from({length: TRAINING_QUOTES.length + 1}, (_, index) =>
      new Date(start + index * 24 * 60 * 60 * 1000).toISOString().slice(0, 10));
    for (let index = 1; index < days.length; index++) {
      const previous = dailyQuoteFor(days[index - 1]);
      const current = dailyQuoteFor(days[index]);
      assert.notEqual(current.text, previous.text);
      assert.notEqual(current.author, previous.author);
    }
  });
});
