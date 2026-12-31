import {WAVE_CHAT_ROUTES} from "../constants/ai.constants";
import {WaveIntent, WaveRoute} from "../models/wave.model";

export type WaveRouteConfig = typeof WAVE_CHAT_ROUTES[WaveRoute];

const REVIEW_PATTERN = new RegExp([
  "\\b(analy[sz]e|review|recap)\\b",
  "\\b(am i|are we) (improving|progressing|on track)\\b",
  "\\b(trend|trends|progress so far|compare|compared)\\b",
].join("|"), "i");

const PERIOD_PATTERN = new RegExp([
  "\\b(this|last|past|my|whole) (week|month|fortnight)\\b",
  "\\bpast \\d+ days\\b",
].join("|"), "i");

const COUNT_PATTERN = new RegExp([
  "\\bhow (many|much|often|far|long)\\b",
  "\\bwhen (did|was|is)\\b",
  "^\\W*(did|have|do|does|has|is|was) ",
].join("|"), "i");

const JUDGEMENT_PATTERN =
  /\b(improv|progress|better|worse|stronger|weaker|consisten|doing)\w*/i;

const isReview = (message: string): boolean =>
  REVIEW_PATTERN.test(message) ||
  (PERIOD_PATTERN.test(message) &&
    (!COUNT_PATTERN.test(message) || JUDGEMENT_PATTERN.test(message)));

const PLAN_EDIT_PATTERN = new RegExp([
  "\\b(new|different|fresh) (plan|program|programme|split|routine)\\b",
  "\\b(build|make|create|design|generate)\\b" +
    "(?!.*\\b(diet|meal|nutrition|food|eating)\\b)[^.?!]{0,60}" +
    "\\b(plan|program|programme|split|routine)\\b",
  "\\b(regenerate|rebuild|redo|restructure)\\b",
  "\\bchange (my |the )?(plan|program|programme|split|schedule|routine)\\b",
  "\\b(reschedule|postpone|push back|shift|move) (my |today'?s |the )?" +
    "(workout|session|training|plan|leg day|push day|pull day)\\b",
  "\\b(swap|replace|substitute)\\b",
  "\\bskip (today|my workout|the workout|training)\\b",
  "\\b(make|keep) (it|today|the session|my workout) (lighter|easier|harder)\\b",
  "\\b(session|workout|training) (lighter|easier|harder|shorter)\\b",
  "\\b(lighter|easier|harder|shorter) (session|workout|training|day)\\b",
  "\\b(deload|more intense)\\b",
].join("|"), "i");

const TRAINING_WORDS = "(chest|back|legs?|arms?|shoulders?|biceps|triceps|" +
  "glutes|core|abs|push|pull|upper|lower|full body|cardio|yoga|rest)";
const WEEKDAY_WORDS = "(mon|tues|wednes|thurs|fri|satur|sun)days?";

const PLAN_WORDS = "(plan|program|programme|split|routine|schedule)";
const NOT_FOOD = "(?!.*\\b(diet|meal|nutrition|food|eating)\\b)";

const PLAN_REQUEST_PATTERN = new RegExp([
  `\\b(want|need|give me|get me|like|follow|start)\\b${NOT_FOOD}` +
    `[^.?!]{0,60}\\b${PLAN_WORDS}\\b`,
  "\\b(\\d+|one|two|three|four|five|six|seven|a|full)[ -]?" +
    `(days?|weeks?|months?|year)\\b${NOT_FOOD}[^.?!]{0,30}` +
    "\\b(plan|program|programme|split|routine)\\b",
  "\\b(ppl|push[ /,]+pull|bro split|upper[ /]+lower|\\dx\\d)\\b(?!.*\\?\\s*$)",
  "\\b(train|work ?out|lift|exercise)\\b[^.?!]{0,40}" +
    "\\b(days (a|per) week|every ?day|daily)\\b",
  `\\b${WEEKDAY_WORDS}\\b[^.?!]{0,30}\\b${TRAINING_WORDS}\\b`,
  "\\b(add|remove|drop|include|put)\\b[^.?!]{0,60}" +
    `\\b(plan|program|programme|routine|split|${TRAINING_WORDS} days?)\\b`,
].join("|"), "i");

const PLAN_QUESTION_PATTERN =
  /\b(plan|program|split|training days?|each day|days a week)\b[^?]*\?\s*$/i;

const LOG_PATTERN = new RegExp([
  "\\b(log|logged|track|record|add|ate|eaten|had|drank|drink)\\b",
  "\\b\\d+(\\.\\d+)?\\s?" +
    "(ml|l|litres?|liters?|kg|lbs?|g|reps?|sets?|hours?|h)\\b",
  "\\b(glass|bottle|cup|bowl|plate|serving|slept|weigh|weighed)\\b",
  "\\b(tick|untick|mark|complete|done with|finished)\\b",
].join("|"), "i");

const REMEMBER_PATTERN = new RegExp([
  "\\b(remember|memori[sz]e)\\b",
  "\\b(don'?t|do not|never) forget\\b",
  "\\bkeep in mind\\b",
  "\\b(make a )?note (that|of)\\b",
].join("|"), "i");

export const asksToRemember = (message: string): boolean =>
  REMEMBER_PATTERN.test(message);

const PLAN_RECAP_PATTERN =
  /\b(shall|should|want me to|ready)\b[^?]*\bbuild\b[^?]*\?\s*$/i;

export const classifyWaveIntent = (
  message: string,
  lastWaveTurn = "",
): WaveIntent => {
  if (PLAN_RECAP_PATTERN.test(lastWaveTurn.trim())) return "planEdit";
  if (PLAN_QUESTION_PATTERN.test(lastWaveTurn.trim())) return "planEdit";
  if (PLAN_EDIT_PATTERN.test(message)) return "planEdit";
  if (PLAN_REQUEST_PATTERN.test(message)) return "planEdit";
  if (isReview(message)) return "review";
  if (LOG_PATTERN.test(message)) return "log";
  return "chat";
};

export const routeOf = (intent: WaveIntent, premium: boolean): WaveRoute =>
  premium && (intent === "review" || intent === "planEdit") ?
    "deep" :
    "light";

export const routeConfigOf = (route: WaveRoute): WaveRouteConfig =>
  WAVE_CHAT_ROUTES[route];
