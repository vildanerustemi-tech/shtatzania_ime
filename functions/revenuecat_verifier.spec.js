

"use strict";

const assert = require("node:assert/strict");
const {test, after} = require("node:test");

const {verifyRevenueCatPremium} = require("./revenuecat_verifier");

const originalFetch = global.fetch;

after(() => {
  global.fetch = originalFetch;
});
/**
 * Simulates a RevenueCat API response for testing.
 *
 * @param {Object} entitlements Mock entitlement data.
 * @param {number} status Simulated HTTP status.
 * @return {void}
 */
function mockRevenueCatResponse(entitlements, status = 200) {
  global.fetch = async () => ({
    ok: status >= 200 && status < 300,
    status,
    json: async () => ({
      subscriber: {entitlements},
    }),
  });
}

test("active subscription grants Premium", async () => {
  mockRevenueCatResponse({
    shtatzania_ime_pro: {
      expires_date: "2099-01-01T00:00:00Z",
    },
  });

  const result = await verifyRevenueCatPremium({
    uid: "test-user",
    apiKey: "test-secret",
  });

  assert.equal(result, true);
});

test("expired subscription denies Premium", async () => {
  mockRevenueCatResponse({
    shtatzania_ime_pro: {
      expires_date: "2020-01-01T00:00:00Z",
    },
  });

  const result = await verifyRevenueCatPremium({
    uid: "test-user",
    apiKey: "test-secret",
  });

  assert.equal(result, false);
});

test("missing entitlement denies Premium", async () => {
  mockRevenueCatResponse({});

  const result = await verifyRevenueCatPremium({
    uid: "test-user",
    apiKey: "test-secret",
  });

  assert.equal(result, false);
});

test("RevenueCat HTTP failure rejects verification", async () => {
  mockRevenueCatResponse({}, 503);

  await assert.rejects(
      verifyRevenueCatPremium({
        uid: "test-user",
        apiKey: "test-secret",
      }),
  );
});

test("missing API key rejects verification", async () => {
  await assert.rejects(
      verifyRevenueCatPremium({
        uid: "test-user",
        apiKey: "",
      }),
  );
});
