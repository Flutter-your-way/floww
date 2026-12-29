import {
  WAVE_CHAT_CLIENT_VERSION,
  WAVE_CHUNK_SEPARATOR,
} from "../constants/ai.constants";
import {WaveAction, WaveAnswer} from "../models/wave.model";

export const UPDATE_APP_REPLY =
  "I can't save that from this version of the app. Update Floww and ask me " +
  "again.";

const CURRENT_CLIENT_ACTIONS = new Set<WaveAction>([
  "logHabit",
  "logWorkout",
  "undoLast",
]);

export const isLegacyClient = (clientVersion: number): boolean =>
  clientVersion < WAVE_CHAT_CLIENT_VERSION;

export const answerForClient = (
  answer: WaveAnswer,
  clientVersion: number,
): WaveAnswer => {
  if (!isLegacyClient(clientVersion)) return answer;
  const actions = answer.actions.filter((item) =>
    !CURRENT_CLIENT_ACTIONS.has(item.action));
  if (actions.length === answer.actions.length) return answer;
  const chunks = [UPDATE_APP_REPLY];
  return {
    ...answer,
    actions,
    chunks,
    reply: chunks.join(WAVE_CHUNK_SEPARATOR),
  };
};
