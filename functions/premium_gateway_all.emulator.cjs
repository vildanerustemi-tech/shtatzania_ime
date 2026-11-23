"use strict";
const assert = require("node:assert/strict");
const admin = require("firebase-admin");
const {handlePremiumGateway} = require("./premium_gateway_core");
const {checkPremiumAiAccess} = require("./premium_access");
const quota = require("./ai_usage_control");
const fixtures = require("./premium_gateway_fixtures.json");

if (!["127.0.0.1:8080", "127.0.0.1:8181"].includes(
    process.env.FIRESTORE_EMULATOR_HOST)) {
  throw new Error("Set FIRESTORE_EMULATOR_HOST to your local 8181/8080 port.");
}
const app = admin.initializeApp({projectId: "demo-shtatzania-ime"});
const db = app.firestore();
const prefix = `all-gateway-test-${Date.now()}-`;
const refs = [];
const originalFetch = global.fetch;
let httpCalls = 0;
global.fetch = async () => {
  httpCalls++;
  throw new Error("External HTTP blocked by integration test.");
};
(async () => {
  try {
    for (const [index, fixture] of fixtures.entries()) {
      for (const mode of ["sq", "en-denied", "en-active-simulated"]) {
        const uid = `${prefix}${index}-${mode}`;
        const ref = db.collection("premium_ai_usage").doc(uid);
        refs.push(ref);
        const language = mode === "sq" ? "sq" : "en";
        const deps = {
          db, quota, now: Date.now,
          authorize: mode === "sq" ?
            (input) => checkPremiumAiAccess({...input, revenueCatApiKey: ""}) :
            async () => mode === "en-active-simulated",
        };
        await assert.rejects(handlePremiumGateway({
          auth: {uid}, data: {...fixture, language},
        }, deps), {
          code: mode === "en-denied" ?
            "permission-denied" : "failed-precondition",
        });
        const saved = await ref.get();
        assert.equal(saved.exists, mode !== "en-denied");
        if (saved.exists) {
          assert.equal(saved.data().count, 0);
          assert.equal(saved.data().leaseToken, null);
          assert.equal(saved.data().leaseUntil, 0);
        }
      }
      console.log(`PASS: ${fixture.feature}/${fixture.operation}`);
    }
    assert.equal(httpCalls, 0);
    console.log("PASS: 13 operations x 3 access modes; zero external HTTP.");
    console.log("English Premium was SIMULATED; Gemini was NOT invoked.");
  } finally {
    global.fetch = originalFetch;
    try { await Promise.all(refs.map((ref) => ref.delete())); }
    finally { await app.delete(); }
  }
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
