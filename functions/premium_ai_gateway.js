"use strict";

const {GatewayError} = require("./premium_gateway_error");

const {onCall, HttpsError} = require("firebase-functions/v2/https");
const {defineSecret} = require("firebase-functions/params");
const admin = require("firebase-admin");
const {checkPremiumAiAccess} = require("./premium_access");
const quota = require("./ai_usage_control");
const {handlePremiumGateway} = require("./premium_gateway_core");
const {generateGeminiResponse} = require("./gemini_client");

const revenueCatApiKey = defineSecret("REVENUECAT_SECRET_API_KEY");
const geminiApiKey = defineSecret("GEMINI_API_KEY");

exports.premiumAiGateway = onCall(
    {
      enforceAppCheck: true,
      maxInstances: 1,
      timeoutSeconds: 60,
      secrets: [revenueCatApiKey, geminiApiKey],
    },
    async (request) => {
      try {
        return await handlePremiumGateway(request, {
          db: admin.firestore(),
          quota,
          ai: {generateGeminiResponse},
          now: Date.now,
          geminiApiKey: geminiApiKey.value(),
          authorize: ({uid, feature, language}) => checkPremiumAiAccess({
            uid, feature, language,
            revenueCatApiKey: language === "en" ?
                revenueCatApiKey.value() : "",
          }),
        });
      } catch (error) {
        // GatewayError codes are already HttpsError codes.
        if (error instanceof GatewayError) {
          throw new HttpsError(error.code, error.message);
        }
        console.error("Premium gateway unexpected failure:", error);
        throw new HttpsError("internal", "Premium gateway unavailable.");
      }
    },
);
