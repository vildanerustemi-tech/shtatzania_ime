"use strict";
const assert = require("node:assert/strict");
const {test} = require("node:test");
const {
  reserveAiRequest,
  finishAiRequest,
  refundAiRequest,
} = require("./ai_usage_control");

/**
 * Creates an in-memory database for unit tests.
 * @return {Object} Simulated database.
 */
function fakeDb() {
  const docs = new Map();
  return {
    collection: (name) => ({doc: (id) => `${name}/${id}`}),
    runTransaction: async (fn) => fn({
      get: async (ref) => ({
        exists: docs.has(ref),
        data: () => ({...docs.get(ref)}),
      }),
      set: (ref, data) => docs.set(ref, {
        ...(docs.get(ref) || {}), ...data,
      }),
      update: (ref, data) => docs.set(ref, {
        ...docs.get(ref), ...data,
      }),
    }),
  };
}

const DAY = Date.parse("2026-11-04T12:00:00Z");

test("Albanian daily limit is 10", async () => {
  const db = fakeDb();
  for (let i = 0; i < 10; i++) {
    const result = await reserveAiRequest({
      db, uid: "sq-user", language: "sq",
      nowMs: DAY + i * 31000,
    });
    assert.equal(result.allowed, true);
    assert.equal(await finishAiRequest({
      db, uid: "sq-user", token: result.token,
    }), true);
  }
  const denied = await reserveAiRequest({
    db, uid: "sq-user", language: "sq",
    nowMs: DAY + 10 * 31000,
  });
  assert.equal(denied.reason, "daily-limit");
});

test("English daily limit is 30", async () => {
  const db = fakeDb();
  for (let i = 0; i < 30; i++) {
    const result = await reserveAiRequest({
      db, uid: "en-user", language: "en",
      nowMs: DAY + i * 31000,
    });
    assert.equal(result.allowed, true);
    await finishAiRequest({
      db, uid: "en-user", token: result.token,
    });
  }
  const denied = await reserveAiRequest({
    db, uid: "en-user", language: "en",
    nowMs: DAY + 30 * 31000,
  });
  assert.equal(denied.reason, "daily-limit");
});

test("in-flight and cooldown are enforced", async () => {
  const db = fakeDb();
  const first = await reserveAiRequest({
    db, uid: "u", language: "sq", nowMs: DAY,
  });
  assert.equal((await reserveAiRequest({
    db, uid: "u", language: "sq", nowMs: DAY + 1000,
  })).reason, "in-flight");
  assert.equal(await finishAiRequest({
    db, uid: "u", token: "wrong",
  }), false);
  assert.equal(await finishAiRequest({
    db, uid: "u", token: first.token,
  }), true);
  assert.equal((await reserveAiRequest({
    db, uid: "u", language: "sq", nowMs: DAY + 2000,
  })).reason, "cooldown");
});

test("language switching shares usage counter", async () => {
  const db = fakeDb();
  const first = await reserveAiRequest({
    db, uid: "u", language: "en", nowMs: DAY,
  });
  await finishAiRequest({
    db, uid: "u", token: first.token,
  });
  const next = await reserveAiRequest({
    db, uid: "u", language: "sq",
    nowMs: DAY + 31000,
  });
  assert.equal(next.allowed, true);
  assert.equal(next.remaining, 8);
});

test("UTC day change resets count", async () => {
  const db = fakeDb();
  const first = await reserveAiRequest({
    db, uid: "u", language: "sq", nowMs: DAY,
  });
  await finishAiRequest({
    db, uid: "u", token: first.token,
  });
  const next = await reserveAiRequest({
    db, uid: "u", language: "sq",
    nowMs: DAY + 86400000,
  });
  assert.equal(next.remaining, 9);
});

test("invalid input fails closed", async () => {
  const db = fakeDb();
  await assert.rejects(reserveAiRequest({
    db, uid: "u/x", language: "sq", nowMs: DAY,
  }));
  await assert.rejects(reserveAiRequest({
    db, uid: "u", language: "fr", nowMs: DAY,
  }));
});

test("refund restores one request", async () => {
  const db = fakeDb();
  const first = await reserveAiRequest({
    db, uid: "refund-user", language: "sq", nowMs: DAY,
  });

  const refunded = await refundAiRequest({
    db, uid: "refund-user", token: first.token, nowMs: DAY,
  });

  assert.equal(refunded, true);

  const next = await reserveAiRequest({
    db, uid: "refund-user", language: "sq",
    nowMs: DAY + 31000,
  });

  assert.equal(next.allowed, true);
  assert.equal(next.remaining, 9);
});

test("refund cannot happen twice", async () => {
  const db = fakeDb();
  const first = await reserveAiRequest({
    db, uid: "double-refund", language: "sq", nowMs: DAY,
  });

  assert.equal(await refundAiRequest({
    db, uid: "double-refund", token: first.token, nowMs: DAY,
  }), true);

  assert.equal(await refundAiRequest({
    db, uid: "double-refund", token: first.token, nowMs: DAY,
  }), false);
});

test("wrong token cannot refund", async () => {
  const db = fakeDb();

  await reserveAiRequest({
    db, uid: "wrong-token", language: "sq", nowMs: DAY,
  });

  assert.equal(await refundAiRequest({
    db, uid: "wrong-token", token: "invalid", nowMs: DAY,
  }), false);
});

test("refund cannot modify next day quota", async () => {
  const db = fakeDb();
  const first = await reserveAiRequest({
    db, uid: "next-day", language: "sq", nowMs: DAY,
  });

  assert.equal(await refundAiRequest({
    db, uid: "next-day", token: first.token,
    nowMs: DAY + 86400000,
  }), false);
});
