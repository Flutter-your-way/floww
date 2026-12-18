import {DocumentData} from "firebase-admin/firestore";
import {recordOf} from "../common/utils";
import {
  USER_COLLECTIONS,
  storeEventsCollection,
  userCollection,
  usersCollection,
} from "../constants/collections";
import {
  ADMIN_SOURCE,
  PREMIUM_ENTITLEMENT,
  PremiumPlan,
  SubscriptionTerm,
  adminAccessOf,
  adminSubscriptionOf,
  hasPremiumAccess,
  isGrantActive,
  planForProduct,
  termForProduct,
} from "./premium.helper";
import {loadActiveUser} from "./user.clock.helper";

const REVENUECAT_API = "https://api.revenuecat.com/v1/subscribers/";
const ANONYMOUS_PREFIX = "$RCAnonymousID:";
const REQUEST_TIMEOUT_MS = 15_000;
const SANDBOX_ENVIRONMENT = "SANDBOX";
const BILLED_EVENTS = ["INITIAL_PURCHASE", "RENEWAL", "NON_RENEWING_PURCHASE"];

export const STORE_SOURCE = "revenuecat";

export type StoreEnvironment = "sandbox" | "production";

export const environmentOf = (isSandbox: boolean): StoreEnvironment =>
  isSandbox ? "sandbox" : "production";

const eventEnvironmentOf = (event: RevenueCatEvent): StoreEnvironment =>
  environmentOf(event.environment === SANDBOX_ENVIRONMENT);

export interface StoreSubscription {
  status: "active" | "cancelled";
  term: SubscriptionTerm;
  planId: string;
  planName: string;
  price: number;
  currency: string;
  periodLabel: string;
  startedAt: string;
  renewsOn: string;
  cancelledAt: string | null;
  trialEndsOn: string | null;
  updatedAt: string;
  isSimulated: boolean;
  environment: StoreEnvironment;
  lastPurchasedAt: string | null;
  source: typeof STORE_SOURCE;
  store: string | null;
  managementUrl: string | null;
  hasBillingIssue: boolean;
}

export interface RevenueCatEvent {
  id?: string;
  type?: string;
  app_user_id?: string;
  original_app_user_id?: string;
  transferred_from?: string[];
  transferred_to?: string[];
  product_id?: string;
  price_in_purchased_currency?: number;
  currency?: string;
  environment?: string;
  purchased_at_ms?: number;
  expiration_at_ms?: number;
  event_timestamp_ms?: number;
  store?: string;
  transaction_id?: string;
  original_transaction_id?: string;
  country_code?: string;
  cancel_reason?: string;
  expiration_reason?: string;
  period_type?: string;
  price?: number;
  new_product_id?: string;
}

const REFUND_REASON = "CUSTOMER_SUPPORT";
const ATTRIBUTES_PATH = "/attributes";

const stringOf = (value: unknown): string | null =>
  typeof value === "string" && value.length > 0 ? value : null;

const isoOf = (value: unknown): string | null => {
  const text = stringOf(value);
  if (!text) return null;
  const time = Date.parse(text);
  return Number.isNaN(time) ? null : new Date(time).toISOString();
};

export const isCustomerId = (id: unknown): id is string =>
  typeof id === "string" && id.length > 0 && !id.startsWith(ANONYMOUS_PREFIX);

export const fetchSubscriber = async (
  uid: string,
  secretKey: string,
): Promise<Record<string, unknown>> => {
  const response = await fetch(`${REVENUECAT_API}${encodeURIComponent(uid)}`, {
    headers: {
      "Authorization": `Bearer ${secretKey}`,
      "Content-Type": "application/json",
    },
    signal: AbortSignal.timeout(REQUEST_TIMEOUT_MS),
  });
  if (!response.ok) {
    throw new Error(`RevenueCat responded ${response.status}`);
  }
  const body = recordOf(await response.json());
  return recordOf(body.subscriber);
};

export const subscriptionFromSubscriber = (
  subscriber: Record<string, unknown>,
  now: Date = new Date(),
): StoreSubscription | null => {
  const entitlement = recordOf(
    recordOf(subscriber.entitlements)[PREMIUM_ENTITLEMENT],
  );
  const productId = stringOf(entitlement.product_identifier);
  if (!productId) return null;

  const plan: PremiumPlan = planForProduct(productId);
  const product = recordOf(recordOf(subscriber.subscriptions)[productId]);
  const refundedAt = isoOf(product.refunded_at);
  const expiresAt = refundedAt ??
    isoOf(entitlement.grace_period_expires_date) ??
    isoOf(entitlement.expires_date) ??
    isoOf(product.expires_date);
  if (!expiresAt) return null;

  const cancelledAt = refundedAt ?? isoOf(product.unsubscribe_detected_at);
  const price = recordOf(product.price);
  const amount = typeof price.amount === "number" ? price.amount : 0;

  const isExpired = Date.parse(expiresAt) <= now.getTime();

  return {
    status: cancelledAt || isExpired ? "cancelled" : "active",
    term: termForProduct(productId),
    planId: productId,
    planName: plan.planLabel,
    price: amount,
    currency: stringOf(price.currency) ?? "",
    periodLabel: plan.periodLabel,
    startedAt: isoOf(product.original_purchase_date) ??
      isoOf(entitlement.purchase_date) ??
      now.toISOString(),
    renewsOn: expiresAt,
    cancelledAt,
    trialEndsOn: product.period_type === "trial" ? expiresAt : null,
    updatedAt: now.toISOString(),
    isSimulated: product.is_sandbox === true,
    environment: environmentOf(product.is_sandbox === true),
    lastPurchasedAt: isoOf(product.purchase_date) ??
      isoOf(entitlement.purchase_date),
    source: STORE_SOURCE,
    store: stringOf(product.store),
    managementUrl: stringOf(subscriber.management_url),
    hasBillingIssue: isoOf(product.billing_issues_detected_at) !== null,
  };
};

const premiumFieldsOf = (
  subscription: StoreSubscription | null,
  now: Date,
): DocumentData => {
  if (!subscription) {
    return {
      isPremium: false,
      subscription: {status: "none", updatedAt: now.toISOString()},
    };
  }
  return {
    isPremium: hasPremiumAccess({subscription}, now),
    planName: subscription.planName,
    subscription,
  };
};

export type SyncedSubscription =
  StoreSubscription | ReturnType<typeof adminSubscriptionOf>;

/**
 * Store state wins while it grants access. Otherwise an active admin grant
 * keeps Premium on. An admin revoke always wins. `update` replaces the whole
 * `subscription` map so no stale store fields survive a source switch.
 */
export const syncCustomer = async (
  uid: string,
  secretKey: string,
): Promise<SyncedSubscription | null | undefined> => {
  const user = await loadActiveUser(uid);
  if (!user) return undefined;

  const now = new Date();
  const ref = usersCollection.doc(uid);
  const access = adminAccessOf(user);

  if (access?.mode === "revoke") {
    if (recordOf(user.subscription).status !== "none") {
      await ref.update({
        isPremium: false,
        subscription: {
          status: "none",
          source: ADMIN_SOURCE,
          updatedAt: now.toISOString(),
        },
      });
    }
    return null;
  }

  const subscription = subscriptionFromSubscriber(
    await fetchSubscriber(uid, secretKey),
    now,
  );
  const storeHasAccess = subscription !== null &&
    hasPremiumAccess({subscription}, now);

  if (!storeHasAccess && access && isGrantActive(access, now)) {
    const granted = adminSubscriptionOf(access, now);
    await ref.update({
      isPremium: true,
      planName: granted.planName,
      subscription: granted,
    });
    return granted;
  }

  const hadSubscription = recordOf(user.subscription).status !== undefined &&
    recordOf(user.subscription).status !== "none";
  if (!subscription && !hadSubscription) return null;

  await ref.update(premiumFieldsOf(subscription, now));
  return subscription;
};

const isoOfMs = (value: unknown): string | null =>
  typeof value === "number" && Number.isFinite(value) ?
    new Date(value).toISOString() :
    null;

export const isRefundEvent = (event: RevenueCatEvent): boolean =>
  event.type === "CANCELLATION" && event.cancel_reason === REFUND_REASON;

export const storeEventOf = (
  event: RevenueCatEvent,
  email: string | null,
  receivedAt: Date = new Date(),
): DocumentData => ({
  id: event.id,
  type: event.type ?? null,
  uid: isCustomerId(event.app_user_id) ? event.app_user_id : null,
  originalUid: isCustomerId(event.original_app_user_id) ?
    event.original_app_user_id :
    null,
  email,
  store: event.store ?? null,
  environment: eventEnvironmentOf(event),
  isSandbox: event.environment === SANDBOX_ENVIRONMENT,
  productId: event.product_id ?? null,
  newProductId: event.new_product_id ?? null,
  periodType: event.period_type ?? null,
  transactionId: event.transaction_id ?? null,
  originalTransactionId: event.original_transaction_id ?? null,
  amount: event.price_in_purchased_currency ?? null,
  currency: event.currency ?? null,
  amountUsd: event.price ?? null,
  countryCode: event.country_code ?? null,
  cancelReason: event.cancel_reason ?? null,
  expirationReason: event.expiration_reason ?? null,
  isRefund: isRefundEvent(event),
  purchasedAt: isoOfMs(event.purchased_at_ms),
  expiresAt: isoOfMs(event.expiration_at_ms),
  eventAt: isoOfMs(event.event_timestamp_ms),
  receivedAt: receivedAt.toISOString(),
  transferredFrom: event.transferred_from ?? null,
  transferredTo: event.transferred_to ?? null,
});

export const recordStoreEvent = async (
  event: RevenueCatEvent,
  email: string | null,
) => {
  if (!event.id) return;
  await storeEventsCollection.doc(event.id).set(storeEventOf(event, email));
};

export const invoiceOf = (event: RevenueCatEvent): DocumentData | null => {
  const amount = event.price_in_purchased_currency;
  if (!event.id || !event.type || !BILLED_EVENTS.includes(event.type)) {
    return null;
  }
  if (typeof amount !== "number" || amount <= 0) return null;

  const productId = event.product_id ?? "";
  const plan = planForProduct(productId);
  return {
    id: event.id,
    amount,
    planLabel: plan.planLabel,
    paidAt: isoOfMs(event.purchased_at_ms) ?? new Date().toISOString(),
    isPaid: true,
    isSimulated: event.environment === SANDBOX_ENVIRONMENT,
    environment: eventEnvironmentOf(event),
    planId: productId || plan.planId,
    currency: event.currency ?? "",
    source: STORE_SOURCE,
    store: event.store ?? null,
    type: event.type,
    periodType: event.period_type ?? null,
    periodStartsAt: isoOfMs(event.purchased_at_ms),
    periodEndsAt: isoOfMs(event.expiration_at_ms),
    amountUsd: event.price ?? null,
    recordedAt: new Date().toISOString(),
    transactionId: event.transaction_id ?? null,
    originalTransactionId: event.original_transaction_id ?? null,
    countryCode: event.country_code ?? null,
    refundedAt: null,
  };
};

export const recordInvoice = async (event: RevenueCatEvent) => {
  const uid = event.app_user_id;
  const invoice = invoiceOf(event);
  if (!isCustomerId(uid) || !invoice) return;
  if (!(await loadActiveUser(uid))) return;
  await userCollection(uid, USER_COLLECTIONS.invoices)
    .doc(invoice.id)
    .set(invoice);
};

export const recordRefund = async (event: RevenueCatEvent) => {
  const uid = event.app_user_id;
  if (!isCustomerId(uid) || !isRefundEvent(event) || !event.transaction_id) {
    return;
  }
  const refundedAt = isoOfMs(event.event_timestamp_ms) ??
    new Date().toISOString();
  const invoices = await userCollection(uid, USER_COLLECTIONS.invoices)
    .where("transactionId", "==", event.transaction_id)
    .get();
  await Promise.all(
    invoices.docs.map((doc) => doc.ref.update({refundedAt})),
  );
};

export const pushCustomerAttributes = async (
  uid: string,
  email: string | null,
  secretKey: string,
) => {
  if (!email) return;
  const response = await fetch(
    `${REVENUECAT_API}${encodeURIComponent(uid)}${ATTRIBUTES_PATH}`,
    {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${secretKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        attributes: {
          $email: {value: email, updated_at_ms: Date.now()},
        },
      }),
      signal: AbortSignal.timeout(REQUEST_TIMEOUT_MS),
    },
  );
  if (!response.ok) {
    throw new Error(`RevenueCat attributes responded ${response.status}`);
  }
};

const NOT_FOUND_STATUS = 404;

export const deleteCustomer = async (uid: string, secretKey: string) => {
  const response = await fetch(`${REVENUECAT_API}${encodeURIComponent(uid)}`, {
    method: "DELETE",
    headers: {
      "Authorization": `Bearer ${secretKey}`,
      "Content-Type": "application/json",
    },
    signal: AbortSignal.timeout(REQUEST_TIMEOUT_MS),
  });
  if (!response.ok && response.status !== NOT_FOUND_STATUS) {
    throw new Error(`RevenueCat delete responded ${response.status}`);
  }
};

export const emailOf = (user: DocumentData | undefined): string | null =>
  stringOf(user?.email);

export const customersOfEvent = (event: RevenueCatEvent): string[] => {
  const ids = event.type === "TRANSFER" ?
    [...(event.transferred_from ?? []), ...(event.transferred_to ?? [])] :
    [event.app_user_id, event.original_app_user_id];
  return [...new Set(ids.filter(isCustomerId))];
};
