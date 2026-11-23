"use strict";

// Backend-only quota reservation. No Gemini invocation.
const {randomUUID} = require("node:crypto");

const LIMITS = Object.freeze({sq: 10, en: 30});
const COOLDOWN_MS = 30_000;
const LEASE_MS = 90_000;
const COLLECTION = "premium_ai_usage";

/**
 * Gets the UTC calendar day.
 * @param {number} nowMs Timestamp in milliseconds.
 * @return {string} UTC date.
 */
function utcDay(nowMs) {
  return new Date(nowMs).toISOString().slice(0, 10);
}

/**
 * Validates the database and user ID.
 * @param {Object} db Firestore instance.
 * @param {string} uid User ID.
 * @return {void}
 */
function validateDbAndUid(db, uid) {
  if (!db || typeof db.runTransaction !== "function") {
    throw new Error("Firestore required");
  }
  if (typeof uid !== "string" || !uid.trim() || uid.includes("/")) {
    throw new Error("Invalid UID");
  }
}

/**
 * Reserves one AI request.
 * @param {Object} options Reservation options.
 * @return {Promise<Object>} Reservation result.
 */
async function reserveAiRequest({db, uid, language, nowMs = Date.now()}) {
  validateDbAndUid(db, uid);
  if (!Object.hasOwn(LIMITS, language)) {
    throw new Error("Invalid language");
  }
  if (!Number.isFinite(nowMs)) {
    throw new Error("Invalid timestamp");
  }

  const day = utcDay(nowMs);
  const ref = db.collection(COLLECTION).doc(uid);

  return db.runTransaction(async (tx) => {
    const snapshot = await tx.get(ref);
    const old = snapshot.exists ? snapshot.data() : {};
    const sameDay = old.day === day;
    const count = sameDay &&
        Number.isSafeInteger(old.count) && old.count >= 0 ?
        old.count : 0;
    const lastRequestAt = sameDay &&
        Number.isFinite(old.lastRequestAt) ? old.lastRequestAt : 0;
    const leaseUntil = Number.isFinite(old.leaseUntil) ?
        old.leaseUntil : 0;

    if (leaseUntil > nowMs) {
      return {allowed: false, reason: "in-flight"};
    }
    if (sameDay && nowMs - lastRequestAt < COOLDOWN_MS) {
      return {allowed: false, reason: "cooldown"};
    }

    const limit = LIMITS[language];
    if (count >= limit) {
      return {allowed: false, reason: "daily-limit"};
    }

    const token = randomUUID();

    tx.set(ref, {
      day,
      count: count + 1,
      lastRequestAt: nowMs,
      leaseUntil: nowMs + LEASE_MS,
      leaseToken: token,
    }, {merge: true});

    return {
      allowed: true,
      token,
      remaining: limit - count - 1,
      day,
    };
  });
}

/**
 * Releases a matching request lease.
 * @param {Object} options Lease options.
 * @return {Promise<boolean>} Whether the lease was released.
 */
async function finishAiRequest({db, uid, token}) {
  validateDbAndUid(db, uid);
  if (typeof token !== "string" || !token) {
    throw new Error("Invalid token");
  }

  const ref = db.collection(COLLECTION).doc(uid);

  return db.runTransaction(async (tx) => {
    const snapshot = await tx.get(ref);

    if (!snapshot.exists || snapshot.data().leaseToken !== token) {
      return false;
    }

    tx.update(ref, {
      leaseUntil: 0,
      leaseToken: null,
    });

    return true;
  });
}

/**
 * Refunds a matching request reservation.
 * @param {Object} options Refund options.
 * @return {Promise<boolean>} Whether the request was refunded.
 */
async function refundAiRequest({
  db,
  uid,
  token,
  nowMs = Date.now(),
}) {
  validateDbAndUid(db, uid);
  if (typeof token !== "string" || !token) {
    throw new Error("Invalid token");
  }
  if (!Number.isFinite(nowMs)) {
    throw new Error("Invalid timestamp");
  }

  const ref = db.collection(COLLECTION).doc(uid);

  return db.runTransaction(async (tx) => {
    const snapshot = await tx.get(ref);
    if (!snapshot.exists) return false;

    const old = snapshot.data();

    if (old.leaseToken !== token ||
        old.day !== utcDay(nowMs) ||
        !Number.isSafeInteger(old.count) ||
        old.count <= 0) {
      return false;
    }

    tx.update(ref, {
      count: old.count - 1,
      leaseUntil: 0,
      leaseToken: null,
    });

    return true;
  });
}

module.exports = {
  LIMITS,
  COOLDOWN_MS,
  LEASE_MS,
  reserveAiRequest,
  finishAiRequest,
  refundAiRequest,
};
