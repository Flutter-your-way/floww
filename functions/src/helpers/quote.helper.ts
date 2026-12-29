import {TRAINING_QUOTES} from "../constants/training.quotes";
import {DailyQuote} from "../types/quote.types";

const DAY_MS = 24 * 60 * 60 * 1000;

export const dailyQuoteFor = (day: string): DailyQuote =>
  TRAINING_QUOTES[
    Math.floor(Date.parse(day) / DAY_MS) % TRAINING_QUOTES.length
  ];
