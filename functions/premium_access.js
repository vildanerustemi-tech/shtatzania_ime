
"use strict";

const {verifyRevenueCatPremium} = require("./revenuecat_verifier");

const PREMIUM_FEATURES = new Set([
  "babyNames",
  "babyShopping",
  "moodTracker",
  "nutritionCoach",
  "pregnancyScan",
  "hospitalBag",
  "dailyCoach",
  "pregnancyJourney",
  "memoryBook",
]);

/**
 * Checks access to a Premium AI feature.
 *
 * The language must come from a validated server-side
 * language policy, not an unchecked request parameter.
 *
 * @param {Object} options Access verification options.
 * @param {string} options.uid Firebase Authentication UID.
 * @param {string} options.feature Requested AI feature.
 * @param {string} options.language Validated app language.
 * @param {string} options.revenueCatApiKey RevenueCat secret API key.
 * @return {Promise<boolean>} Whether access is allowed.
 */
async function checkPremiumAiAccess({
  uid,
  feature,
  language,
  revenueCatApiKey,
}) {
  if (typeof uid !== "string" || !uid.trim()) {
    return false;
  }

  if (!PREMIUM_FEATURES.has(feature)) {
    return false;
  }

  if (language === "sq") {
    return true;
  }

  if (language !== "en") {
    return false;
  }

  return verifyRevenueCatPremium({
    uid,
    apiKey: revenueCatApiKey,
  });
}

module.exports = {
  PREMIUM_FEATURES,
  checkPremiumAiAccess,
};
