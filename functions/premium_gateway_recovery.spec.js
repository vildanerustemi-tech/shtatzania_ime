"use strict";
const assert = require("node:assert/strict");
const {test} = require("node:test");
const {handlePremiumGateway} = require("./premium_gateway_core");

/**
 * Creates isolated dependencies without external services.
 * @return {Object} Test dependencies and request.
 */
function fixture() {
  const calls = [];
  const request = {
    auth: {uid: "recovery-test"},
    data: {
      feature: "babyNames", operation: "generateNames", language: "sq",
      input: {
        gender: "uniseks", style: "Modern", origin: "Albanian", meanings: [],
      },
    },
  };
  const deps = {
    calls, db: {}, now: Date.now, geminiApiKey: "mock-only",
    authorize: async () => true,
    quota: {
      reserveAiRequest: async () => {
        calls.push("reserve");
        return {allowed: true, token: "test-token"};
      },
      finishAiRequest: async () => {
        calls.push("finish");
        return true;
      },
      refundAiRequest: async () => {
        calls.push("refund");
        return true;
      },
    },
    ai: {
      generateGeminiResponse: async () => {
        calls.push("ai");
        return JSON.stringify([{name: "Test", meaning: "Example"}]);
      },
    },
  };
  return {request, deps, calls};
}

test("authorization hang reaches deadline without reservation", async () => {
  const {request, deps, calls} = fixture();
  deps.deadlineMs = 5;
  deps.authorize = () => new Promise(() => {});
  await assert.rejects(handlePremiumGateway(request, deps), {
    code: "deadline-exceeded",
  });
  assert.deepEqual(calls, []);
});

test("late reservation is refunded without starting Gemini", async () => {
  const {request, deps, calls} = fixture();
  deps.deadlineMs = 5;
  deps.quota.reserveAiRequest = () => new Promise((resolve) => {
    calls.push("reserve");
    setTimeout(() => resolve({allowed: true, token: "test-token"}), 20);
  });
  await assert.rejects(handlePremiumGateway(request, deps), {
    code: "deadline-exceeded",
  });
  assert.deepEqual(calls, ["reserve", "refund"]);
});

test("late AI response is refunded and never finalized", async () => {
  const {request, deps, calls} = fixture();
  deps.deadlineMs = 5;
  deps.ai.generateGeminiResponse = () => new Promise((resolve) => {
    calls.push("ai");
    setTimeout(() => resolve(JSON.stringify([
      {name: "Test", meaning: "Example"},
    ])), 20);
  });
  await assert.rejects(handlePremiumGateway(request, deps), {
    code: "deadline-exceeded",
  });
  assert.deepEqual(calls, ["reserve", "ai", "refund"]);
});

test("false finalization is reported and recovery attempted", async () => {
  const {request, deps, calls} = fixture();
  deps.quota.finishAiRequest = async () => {
    calls.push("finish");
    return false;
  };
  await assert.rejects(handlePremiumGateway(request, deps), {
    code: "unavailable", message: "Quota finalization failed.",
  });
  assert.deepEqual(calls, ["reserve", "ai", "finish", "refund"]);
});

test("false refund is reported as recovery failure", async () => {
  const {request, deps} = fixture();
  deps.ai.generateGeminiResponse = async () => "invalid-json";
  deps.quota.refundAiRequest = async () => false;
  await assert.rejects(handlePremiumGateway(request, deps), {
    code: "unavailable", message: "AI quota recovery failed.",
  });
});

test("refund outage is reported without exposing private errors", async () => {
  const {request, deps} = fixture();
  deps.ai.generateGeminiResponse = async () => {
    throw new Error("private-provider-details");
  };
  deps.quota.refundAiRequest = async () => {
    throw new Error("private-database-details");
  };
  await assert.rejects(handlePremiumGateway(request, deps), {
    code: "unavailable", message: "AI quota recovery failed.",
  });
});

test("denied reservation never invokes AI or refund", async () => {
  const {request, deps, calls} = fixture();
  deps.quota.reserveAiRequest = async () => {
    calls.push("reserve");
    return {allowed: false, reason: "cooldown"};
  };
  await assert.rejects(handlePremiumGateway(request, deps), {
    code: "resource-exhausted", message: "cooldown",
  });
  assert.deepEqual(calls, ["reserve"]);
});
