import {DocumentData} from "firebase-admin/firestore";
import {listOf, recordOf} from "../common/utils";

export const MINIMUM_AGE = 18;
export const UNDERAGE_MESSAGE =
  "FLOWW is for adults for now. We'd love to have you at 18.";

const YES = "Yes";
const NONE = "None";
const BLOOD_PRESSURE = "High blood pressure";
const BOTH = "Both";
const CONTROLLED = "Yes";
const KIDNEY_DISEASE = "Kidney disease";

const STANDARD_MAX_DEFICIT = 0.2;
const CONDITION_MAX_DEFICIT = 0.1;
const KIDNEY_PROTEIN_PER_KG = 0.8;

const PART_A_IDS = [
  "parq_heart",
  "parq_chest_pain",
  "parq_dizzy",
  "parq_chronic",
  "parq_joint",
  "parq_supervised",
  "parq_surgery",
  "parq_pregnant",
];

export interface HealthScreening {
  isComplete: boolean;
  needsClearance: boolean;
  pregnant: boolean;
  hasConditions: boolean;
  hasKidneyDisease: boolean;
}

export const ageOf = (
  value: unknown,
  now: Date = new Date(),
): number | null => {
  if (typeof value !== "string") return null;
  const birth = new Date(value);
  if (Number.isNaN(birth.getTime())) return null;
  let age = now.getUTCFullYear() - birth.getUTCFullYear();
  const hadBirthday = now.getUTCMonth() > birth.getUTCMonth() ||
    (now.getUTCMonth() === birth.getUTCMonth() &&
      now.getUTCDate() >= birth.getUTCDate());
  if (!hadBirthday) age -= 1;
  return age;
};

export const isUnderage = (
  details: DocumentData,
  now: Date = new Date(),
): boolean => {
  const age = ageOf(recordOf(details.profile).dateOfBirth, now);
  return age !== null && age < MINIMUM_AGE;
};

export const healthScreeningOf = (details: DocumentData): HealthScreening => {
  const health = recordOf(details.healthDiet);
  const check = recordOf(health.healthCheck);
  const yes = (id: string) => check[id] === YES;
  const heartType = check.parq_heart_type;
  const heart = yes("parq_heart");
  const highBloodPressure = heart &&
    (heartType === BLOOD_PRESSURE || heartType === BOTH);
  const heartCondition = heart && heartType !== BLOOD_PRESSURE;
  const bloodPressureNeedsClearance = highBloodPressure &&
    check.bp_controlled !== CONTROLLED;
  const conditions = listOf(health.healthConditions)
    .filter((item): item is string =>
      typeof item === "string" && item !== NONE);
  const pregnant = yes("parq_pregnant");
  return {
    isComplete: PART_A_IDS.every((id) => typeof check[id] === "string"),
    needsClearance: heartCondition ||
      yes("parq_chest_pain") ||
      yes("parq_dizzy") ||
      yes("parq_supervised") ||
      yes("parq_surgery") ||
      pregnant ||
      bloodPressureNeedsClearance,
    pregnant,
    hasConditions: conditions.length > 0,
    hasKidneyDisease: conditions.includes(KIDNEY_DISEASE),
  };
};

export const maxDeficitShareOf = (screening: HealthScreening): number => {
  if (screening.pregnant) return 0;
  if (screening.hasConditions || screening.needsClearance) {
    return CONDITION_MAX_DEFICIT;
  }
  return STANDARD_MAX_DEFICIT;
};

export const proteinPerKgCapOf = (
  screening: HealthScreening,
): number | null =>
  screening.hasKidneyDisease ? KIDNEY_PROTEIN_PER_KG : null;
