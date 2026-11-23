"use strict";
const assert = require("node:assert/strict");
const admin = require("firebase-admin");
const {handlePremiumGateway} = require("./premium_gateway_core");
const quota = require("./ai_usage_control");
const {checkPremiumAiAccess} = require("./premium_access");

if (process.env.FIRESTORE_EMULATOR_HOST !== "127.0.0.1:8080") {
  throw new Error("Set FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 first.");
}
const app = admin.initializeApp({projectId: "demo-shtatzania-ime"});
const db = app.firestore();
const uid = `gateway-local-${Date.now()}`;
const ref = db.collection("premium_ai_usage").doc(uid);
const nowMs = Date.parse("2026-11-04T12:00:00Z");
const originalFetch = global.fetch;
let externalCalls = 0;
global.fetch = async () => {
  externalCalls++;
  throw new Error("External HTTP is blocked by this test.");
};
const request = {
  auth: {uid},
  data: {feature: "babyNames", language: "sq", input: {
    gender: "vajzë", style: "Modern", origin: "Shqiptar", meanings: [],
  }},
};
const deps = {
  db, quota, now: () => nowMs,
  authorize: (input) => checkPremiumAiAccess({
    ...input, revenueCatApiKey: "",
  }),
};
(async () => {
  try {
    await assert.rejects(handlePremiumGateway(request, deps), {
      code: "failed-precondition",
    });
    let saved = (await ref.get()).data();
    assert.equal(saved.count, 0);
    assert.equal(saved.leaseToken, null);
    assert.equal(saved.leaseUntil, 0);
    assert.equal(externalCalls, 0);
    console.log("PASS: Albanian free, reserve/refund, no external calls.");

    await assert.rejects(handlePremiumGateway(request, deps), {
      code: "resource-exhausted", message: "cooldown",
    });
    console.log("PASS: repeated gateway request respects cooldown.");

    await ref.delete();
    request.data.language = "en";
    const denied = {...deps, authorize: async () => false};
    await assert.rejects(handlePremiumGateway(request, denied), {
      code: "permission-denied",
    });
    assert.equal((await ref.get()).exists, false);
    console.log("PASS: English without Premium creates no usage document.");

    // Only this test injects a Premium result; no such bypass in the gateway.
    const premiumFixture = {...deps, authorize: async () => true};
    await assert.rejects(handlePremiumGateway(request, premiumFixture), {
      code: "failed-precondition",
    });
    saved = (await ref.get()).data();
    assert.equal(saved.count, 0);
    assert.equal(saved.leaseToken, null);
    assert.equal(externalCalls, 0);
    console.log("PASS: simulated English Premium reserve/refund; no Gemini.");
  } finally {
    global.fetch = originalFetch;
    await ref.delete();
    await app.delete();
  }
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
