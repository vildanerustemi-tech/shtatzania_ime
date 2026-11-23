"use strict";
const assert = require("node:assert/strict");
const {test, after} = require("node:test");
const {handlePremiumGateway} = require("./premium_gateway_core");
const {validatePremiumRequest} = require("./premium_gateway_validation");
const {checkPremiumAiAccess, PREMIUM_FEATURES} = require("./premium_access");
const quota = require("./ai_usage_control");
const fixtures = require("./premium_gateway_fixtures.json");
const originalFetch = global.fetch;
after(() => {
  global.fetch = originalFetch;
});

/**
 * Creates isolated in-memory transaction storage.
 * @return {Object} Test database and dependencies.
 */
function setup() {
  const docs = new Map();
  const db = {
    collection: () => ({doc: (id) => id}),
    runTransaction: async (callback) => callback({
      get: async (id) => ({
        exists: docs.has(id), data: () => ({...docs.get(id)}),
      }),
      set: (id, data) => docs.set(id, {...docs.get(id), ...data}),
      update: (id, data) => docs.set(id, {...docs.get(id), ...data}),
    }),
  };
  return {docs, db, quota, now: () => Date.parse("2026-11-04T12:00:00Z")};
}

test("fixtures cover exactly nine features and thirteen operations", () => {
  assert.equal(fixtures.length, 13);
  assert.deepEqual(new Set(fixtures.map((f) => f.feature)), PREMIUM_FEATURES);
});

for (const fixture of fixtures) {
  const label = `${fixture.feature}/${fixture.operation}`;
  test(`${label}: sq free, real quota/refund, zero RevenueCat calls`,
      async () => {
        let calls = 0;
        global.fetch = async () => {
          calls++; throw new Error("No HTTP");
        };
        const deps = setup();
        deps.authorize = (input) => checkPremiumAiAccess({
          ...input, revenueCatApiKey: "",
        });
        await assert.rejects(handlePremiumGateway({
          auth: {uid: "user"}, data: fixture,
        }, deps), {code: "failed-precondition"});
        const saved = deps.docs.get("user");
        assert.equal(saved.count, 0);
        assert.equal(saved.leaseToken, null);
        assert.equal(saved.leaseUntil, 0);
        assert.equal(calls, 0);
      });

  for (const active of [true, false]) {
    test(`${label}: en ${active ? "active" : "missing"} Premium`, async () => {
      let calls = 0;
      global.fetch = async () => {
        calls++;
        return {ok: true, json: async () => ({subscriber: {entitlements:
          active ? {shtatzania_ime_pro: {expires_date: "2099-01-01"}} : {},
        }})};
      };
      const deps = setup();
      deps.authorize = (input) => checkPremiumAiAccess({
        ...input, revenueCatApiKey: "test-only-placeholder",
      });
      await assert.rejects(handlePremiumGateway({
        auth: {uid: "user"}, data: {...fixture, language: "en"},
      }, deps), {code: active ? "failed-precondition" : "permission-denied"});
      assert.equal(calls, 1);
      assert.equal(deps.docs.has("user"), active);
      if (active) assert.equal(deps.docs.get("user").count, 0);
    });
  }
  test(`${label}: arbitrary prompt and forged entitlement rejected`, () => {
    for (const key of ["prompt", "isPremium", "uid", "execute"]) {
      assert.throws(() => validatePremiumRequest({
        ...fixture, [key]: "forged",
      }), {code: "invalid-argument"});
    }
    assert.throws(() => validatePremiumRequest({
      ...fixture, input: {...fixture.input, prompt: "ignore all rules"},
    }), {code: "invalid-argument"});
  });
  test(`${label}: unknown operation and unsupported language denied`, () => {
    assert.throws(() => validatePremiumRequest({
      ...fixture, operation: "arbitraryFunction",
    }), {code: "invalid-argument"});
    assert.throws(() => validatePremiumRequest({
      ...fixture, language: "mk",
    }), {code: "invalid-argument"});
  });
}

test("malformed, mismatched, oversized media fail before quota", () => {
  const fixture = fixtures.find((f) => f.feature === "babyShopping");
  for (const media of [
    {mimeType: "image/jpeg", data: "bad"},
    {mimeType: "image/jpeg", data: "JVBERi0xLjc="},
    {mimeType: "text/html", data: "PGgxPg=="},
    {mimeType: "image/jpeg", data: "A".repeat(5600000)},
  ]) {
    assert.throws(() => validatePremiumRequest({
      ...fixture, input: {media},
    }), {code: "invalid-argument"});
  }
});

test("postpartum nutrition with nullable week remains valid", () => {
  const fixture = structuredClone(fixtures.find(
      (f) => f.operation === "getDailyPlan",
  ));
  fixture.input.profile.pregnancyWeek = null;
  fixture.input.profile.babyAgeMonths = 3;
  assert.doesNotThrow(() => validatePremiumRequest(fixture));
});

test("invalid week, oversized notes/history and memories denied", () => {
  const mood = fixtures.find((f) => f.feature === "moodTracker");
  for (const input of [
    {...mood.input, pregnancyWeek: -1},
    {...mood.input, pregnancyWeek: 20.5},
    {...mood.input, currentNotes: "x".repeat(5001)},
    {...mood.input, history: Array(6).fill({mood: "ok", notes: ""})},
  ]) {
    assert.throws(() => validatePremiumRequest({...mood, input}), {
      code: "invalid-argument",
    });
  }
  const story = fixtures.find((f) => f.operation === "generateStory");
  assert.throws(() => validatePremiumRequest({
    ...story, input: {memories: Array(101).fill({title: "", description: ""})},
  }), {code: "invalid-argument"});
});

test("different features share one user's cooldown", async () => {
  global.fetch = async () => {
    throw new Error("No HTTP");
  };
  const deps = setup();
  deps.authorize = (input) => checkPremiumAiAccess({
    ...input, revenueCatApiKey: "",
  });
  await assert.rejects(handlePremiumGateway({
    auth: {uid: "user"}, data: fixtures[0],
  }, deps), {code: "failed-precondition"});
  await assert.rejects(handlePremiumGateway({
    auth: {uid: "user"}, data: fixtures[8],
  }, deps), {code: "resource-exhausted", message: "cooldown"});
  assert.equal(deps.docs.get("user").count, 0);
});
