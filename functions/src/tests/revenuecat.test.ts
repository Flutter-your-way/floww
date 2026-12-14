import {strict as assert} from "node:assert";
import {describe, it} from "node:test";
import {
  RevenueCatEvent,
  customersOfEvent,
  invoiceOf,
  isRefundEvent,
  storeEventOf,
} from "../helpers/revenuecat.helper";

const RECEIVED = new Date("2026-12-09T10:00:00.000Z");

const playPurchase: RevenueCatEvent = {
  id: "evt_play_1",
  type: "INITIAL_PURCHASE",
  app_user_id: "uid_play",
  original_app_user_id: "uid_play",
  product_id: "floww_premium_yearly:yearly",
  price_in_purchased_currency: 4000,
  currency: "INR",
  price: 47.5,
  environment: "PRODUCTION",
  store: "PLAY_STORE",
  transaction_id: "GPA.1234-5678-9012-34567",
  original_transaction_id: "GPA.1234-5678-9012-34567",
  country_code: "IN",
  period_type: "NORMAL",
  purchased_at_ms: Date.parse("2026-12-09T08:10:00.000Z"),
  expiration_at_ms: Date.parse("2027-12-09T08:10:00.000Z"),
  event_timestamp_ms: Date.parse("2026-12-09T08:10:05.000Z"),
};

const refund: RevenueCatEvent = {
  ...playPurchase,
  id: "evt_play_refund",
  type: "CANCELLATION",
  cancel_reason: "CUSTOMER_SUPPORT",
  price_in_purchased_currency: -4000,
  price: -47.5,
};

describe("RevenueCat store ledger", () => {
  it("keeps the store order id and buyer on every event", () => {
    const record = storeEventOf(playPurchase, "buyer@floww.app", RECEIVED);
    assert.equal(record.uid, "uid_play");
    assert.equal(record.email, "buyer@floww.app");
    assert.equal(record.store, "PLAY_STORE");
    assert.equal(record.transactionId, "GPA.1234-5678-9012-34567");
    assert.equal(record.amount, 4000);
    assert.equal(record.amountUsd, 47.5);
    assert.equal(record.isRefund, false);
    assert.equal(record.environment, "production");
    assert.equal(record.isSandbox, false);
    assert.equal(record.purchasedAt, "2026-12-09T08:10:00.000Z");
    assert.equal(record.expiresAt, "2027-12-09T08:10:00.000Z");
    assert.equal(record.receivedAt, RECEIVED.toISOString());
  });

  it("drops anonymous RevenueCat ids from the buyer", () => {
    const record = storeEventOf(
      {...playPurchase, app_user_id: "$RCAnonymousID:abc"},
      null,
      RECEIVED,
    );
    assert.equal(record.uid, null);
  });

  it("flags a support refund but not a plain cancellation", () => {
    assert.equal(isRefundEvent(refund), true);
    assert.equal(
      isRefundEvent({...refund, cancel_reason: "UNSUBSCRIBE"}),
      false,
    );
    assert.equal(storeEventOf(refund, null, RECEIVED).isRefund, true);
  });
});

describe("RevenueCat invoices", () => {
  it("records the store transaction on a paid invoice", () => {
    const invoice = invoiceOf(playPurchase);
    assert.ok(invoice);
    assert.equal(invoice.transactionId, "GPA.1234-5678-9012-34567");
    assert.equal(invoice.store, "PLAY_STORE");
    assert.equal(invoice.countryCode, "IN");
    assert.equal(invoice.isPaid, true);
    assert.equal(invoice.isSimulated, false);
    assert.equal(invoice.refundedAt, null);
    assert.equal(invoice.environment, "production");
    assert.equal(invoice.periodStartsAt, "2026-12-09T08:10:00.000Z");
    assert.equal(invoice.periodEndsAt, "2027-12-09T08:10:00.000Z");
  });

  it("marks sandbox purchases as simulated", () => {
    const sandbox = invoiceOf({...playPurchase, environment: "SANDBOX"});
    assert.equal(sandbox?.isSimulated, true);
    assert.equal(sandbox?.environment, "sandbox");
    assert.equal(
      storeEventOf({...playPurchase, environment: "SANDBOX"}, null, RECEIVED)
        .isSandbox,
      true,
    );
  });

  it("skips refunds, free trials and non-billing events", () => {
    assert.equal(invoiceOf(refund), null);
    assert.equal(
      invoiceOf({...playPurchase, price_in_purchased_currency: 0}),
      null,
    );
    assert.equal(invoiceOf({...playPurchase, type: "EXPIRATION"}), null);
  });

  it("syncs both sides of a transfer", () => {
    assert.deepEqual(
      customersOfEvent({
        type: "TRANSFER",
        transferred_from: ["uid_a", "$RCAnonymousID:x"],
        transferred_to: ["uid_b"],
      }),
      ["uid_a", "uid_b"],
    );
  });
});
