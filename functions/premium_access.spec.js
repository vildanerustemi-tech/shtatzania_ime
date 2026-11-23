
"use strict";

const assert = require("node:assert/strict");
const {test, after} = require("node:test");

const {
  PREMIUM_FEATURES,
  checkPremiumAiAccess,
} = require("./premium_access");

const originalFetch = global.fetch;

after(() => {
  global.fetch = originalFetch;
});

/**
 * Simulates a RevenueCat subscriber API response.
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

test("catalog contains exactly nine Premium features", () => {
  assert.equal(PREMIUM_FEATURES.size, 9);
});

test("Albanian access is free without RevenueCat", async () => {
  global.fetch = async () => {
    throw new Error("RevenueCat should not be called.");
  };

  const result = await checkPremiumAiAccess({
    uid: "test-user",
    feature: "babyNames",
    language: "sq",
    revenueCatApiKey: "",
  });

  assert.equal(result, true);
});

test("English access works with active Premium", async () => {
  mockRevenueCatResponse({
    shtatzania_ime_pro: {
      expires_date: "2099-01-01T00:00:00Z",
    },
  });

  const result = await checkPremiumAiAccess({
    uid: "test-user",
    feature: "babyNames",
    language: "en",
    revenueCatApiKey: "test-secret",
  });

  assert.equal(result, true);
});

test("English access denied without entitlement", async () => {
  mockRevenueCatResponse({});

  const result = await checkPremiumAiAccess({
    uid: "test-user",
    feature: "babyNames",
    language: "en",
    revenueCatApiKey: "test-secret",
  });

  assert.equal(result, false);
});

test("English access denied with expired Premium", async () => {
  mockRevenueCatResponse({
    shtatzania_ime_pro: {
      expires_date: "2020-01-01T00:00:00Z",
    },
  });

  const result = await checkPremiumAiAccess({
    uid: "test-user",
    feature: "babyNames",
    language: "en",
    revenueCatApiKey: "test-secret",
  });

  assert.equal(result, false);
});

test("unknown feature is denied", async () => {
  const result = await checkPremiumAiAccess({
    uid: "test-user",
    feature: "unknownFeature",
    language: "sq",
    revenueCatApiKey: "",
  });

  assert.equal(result, false);
});

test("unsupported language is denied", async () => {
  const result = await checkPremiumAiAccess({
    uid: "test-user",
    feature: "babyNames",
    language: "fr",
    revenueCatApiKey: "",
  });

  assert.equal(result, false);
});

test("missing Firebase UID is denied", async () => {
  const result = await checkPremiumAiAccess({
    uid: "",
    feature: "babyNames",
    language: "sq",
    revenueCatApiKey: "",
  });

  assert.equal(result, false);
});

test("RevenueCat HTTP failure rejects access check", async () => {
  mockRevenueCatResponse({}, 503);

  await assert.rejects(
      checkPremiumAiAccess({
        uid: "test-user",
        feature: "babyNames",
        language: "en",
        revenueCatApiKey: "test-secret",
      }),
  );
});
