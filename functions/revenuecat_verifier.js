

"use strict";

const REVENUECAT_API_BASE = "https://api.revenuecat.com/v1";
const ENTITLEMENT_ID = "shtatzania_ime_pro";
const REQUEST_TIMEOUT_MS = 10000;

/**
 * Verifies a RevenueCat entitlement using Firebase UID.
 *
 * @param {Object} options Verification options.
 * @param {string} options.uid Firebase Authentication UID.
 * @param {string} options.apiKey RevenueCat server API key.
 * @return {Promise<boolean>} Whether Premium is active.
 */
async function verifyRevenueCatPremium({uid, apiKey}) {
  if (typeof uid !== "string" || !uid.trim() ||
      uid.length > 256) {
    throw new Error("Invalid Firebase UID.");
  }

  if (typeof apiKey !== "string" || !apiKey.trim()) {
    throw new Error("RevenueCat API key is not configured.");
  }
  console.log("RC verifier diagnostics:", {
    keyLength: apiKey.length,
    startsWithSk: apiKey.startsWith("sk_"),
    hasWhitespace: apiKey !== apiKey.trim(),
    uidLength: uid.length,
  });
  const cleanApiKey = apiKey.trim();
  const controller = new AbortController();
  const timeout = setTimeout(
      () => controller.abort(),
      REQUEST_TIMEOUT_MS,
  );

  try {
    const url = `${REVENUECAT_API_BASE}/subscribers/` +
      encodeURIComponent(uid);

    const response = await fetch(url, {
      method: "GET",
      headers: {
        "Authorization": `Bearer ${cleanApiKey}`,
        "Accept": "application/json",
      },
      signal: controller.signal,
    });

    console.log("RC API response status:", response.status);
    if (!response.ok) {
      throw new Error(
          `RevenueCat verification failed: HTTP ${response.status}`,
      );
    }

    const body = await response.json();
    const entitlement =
      body?.subscriber?.entitlements?.[ENTITLEMENT_ID];

    if (!entitlement) {
      return false;
    }

    const expiresDate = entitlement.expires_date;

    if (expiresDate === null) {
      return true;
    }

    if (typeof expiresDate !== "string") {
      return false;
    }

    const expiresAt = Date.parse(expiresDate);

    return Number.isFinite(expiresAt) &&
      expiresAt > Date.now();
  } finally {
    clearTimeout(timeout);
  }
}

module.exports = {verifyRevenueCatPremium};
