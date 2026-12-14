import {timingSafeEqual} from "node:crypto";
import {Request, Response} from "express";
import {logger} from "firebase-functions";
import {StatusCodes} from "http-status-codes";
import {ApiError, sendData} from "../common/api.error";
import {recordOf} from "../common/utils";
import {
  revenueCatSecretKey,
  revenueCatWebhookAuth,
} from "../constants/secrets";
import {
  RevenueCatEvent,
  customersOfEvent,
  emailOf,
  isCustomerId,
  pushCustomerAttributes,
  recordInvoice,
  recordRefund,
  recordStoreEvent,
  syncCustomer,
} from "../helpers/revenuecat.helper";
import {loadActiveUser} from "../helpers/user.clock.helper";

const BEARER_PREFIX = "Bearer ";

const linkEmail = async (
  uid: string,
  email: string | null,
  secretKey: string,
) => {
  try {
    await pushCustomerAttributes(uid, email, secretKey);
  } catch (error) {
    logger.warn("revenuecat: email attribute failed", {uid, error});
  }
};

const matchesSecret = (header: string | undefined, secret: string) => {
  if (!header || !secret) return false;
  const value = header.startsWith(BEARER_PREFIX) ?
    header.slice(BEARER_PREFIX.length).trim() :
    header.trim();
  const given = Buffer.from(value);
  const expected = Buffer.from(secret);
  return given.length === expected.length && timingSafeEqual(given, expected);
};

export const handleSyncPremium = async (req: Request, res: Response) => {
  const uid = req.user.uid;
  let subscription;
  try {
    subscription = await syncCustomer(uid, revenueCatSecretKey.value());
  } catch (error) {
    logger.error("syncPremium: RevenueCat lookup failed", {uid, error});
    throw new ApiError(
      "INTERNAL",
      "Could not confirm your purchase yet. Please tap Restore Purchases.",
    );
  }
  if (subscription === undefined) {
    throw new ApiError("UNAUTHORIZED", "Please sign in again.");
  }
  await linkEmail(
    uid,
    emailOf(await loadActiveUser(uid)),
    revenueCatSecretKey.value(),
  );
  sendData(res, {subscription});
};

export const handleRevenueCatWebhook = async (req: Request, res: Response) => {
  const secret = revenueCatWebhookAuth.value();
  if (!matchesSecret(req.headers.authorization, secret)) {
    res.status(StatusCodes.UNAUTHORIZED).json({received: false});
    return;
  }

  const event = recordOf(recordOf(req.body).event) as RevenueCatEvent;
  logger.info("revenuecatWebhook: event", {
    id: event.id,
    type: event.type,
    environment: event.environment,
    store: event.store,
    appUserId: event.app_user_id,
    transactionId: event.transaction_id,
    cancelReason: event.cancel_reason,
  });

  try {
    const secretKey = revenueCatSecretKey.value();
    const uid = event.app_user_id;
    const email = isCustomerId(uid) ? emailOf(await loadActiveUser(uid)) : null;
    await recordStoreEvent(event, email);
    await recordInvoice(event);
    await recordRefund(event);
    if (isCustomerId(uid)) await linkEmail(uid, email, secretKey);
    for (const uid of customersOfEvent(event)) {
      await syncCustomer(uid, secretKey);
    }
  } catch (error) {
    logger.error("revenuecatWebhook: processing failed", {id: event.id, error});
    res.status(StatusCodes.INTERNAL_SERVER_ERROR).json({received: false});
    return;
  }

  res.status(StatusCodes.OK).json({received: true});
};
