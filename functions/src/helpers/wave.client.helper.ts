import {
  WAVE_CHAT_CLIENT_VERSION,
  WAVE_CHUNK_SEPARATOR,
  WAVE_GROUP_UNDO_CLIENT_VERSION,
} from "../constants/ai.constants";
import {
  WaveAction,
  WaveActionItem,
  WaveAnswer,
} from "../models/wave.model";
import {HOME_GYM, NO_EQUIPMENT} from "../models/workout.plan.request.model";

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

export const undoesWholeMessage = (clientVersion: number): boolean =>
  clientVersion >= WAVE_GROUP_UNDO_CLIENT_VERSION;

const withKnownEquipment = (item: WaveActionItem): WaveActionItem =>
  item.planRequest?.equipment === NO_EQUIPMENT ?
    {...item, planRequest: {...item.planRequest, equipment: HOME_GYM}} :
    item;

export const answerForClient = (
  answer: WaveAnswer,
  clientVersion: number,
): WaveAnswer => {
  if (undoesWholeMessage(clientVersion)) return answer;
  const known = answer.actions.map(withKnownEquipment);
  const actions = isLegacyClient(clientVersion) ?
    known.filter((item) => !CURRENT_CLIENT_ACTIONS.has(item.action)) :
    known;
  if (actions.length === known.length) return {...answer, actions};
  const chunks = [UPDATE_APP_REPLY];
  return {
    ...answer,
    actions,
    chunks,
    reply: chunks.join(WAVE_CHUNK_SEPARATOR),
  };
};
