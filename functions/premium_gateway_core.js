"use strict";

const {GatewayError} = require("./premium_gateway_error");
const {validatePremiumRequest, validateAiResponse} =
    require("./premium_gateway_validation");
const {buildPrompt} = require("./premium_prompts");

/**
 * Rejects work after the request deadline.
 * @param {AbortSignal} signal Request cancellation signal.
 * @return {void} No return value.
 */
function checkDeadline(signal) {
  if (signal.aborted) {
    throw new GatewayError("deadline-exceeded", "AI request timed out.");
  }
}

/**
 * Waits for read-only authorization, stopping the wait at the deadline.
 * The underlying verifier retains its own network timeout.
 * @param {Promise<boolean>} pending Authorization result.
 * @param {AbortSignal} signal Request signal.
 * @return {Promise<boolean>} Authorization result.
 */
function awaitAuthorization(pending, signal) {
  return new Promise((resolve, reject) => {
    const onAbort = () => reject(new GatewayError(
        "deadline-exceeded", "AI request timed out.",
    ));
    signal.addEventListener("abort", onAbort, {once: true});
    pending.then(resolve, reject).finally(() => {
      signal.removeEventListener("abort", onAbort);
    });
    if (signal.aborted) onAbort();
  });
}

/**
 * Checks authorization before reserving quota.
 * @param {string} uid Firebase user ID.
 * @param {Object} data Validated feature request.
 * @param {Object} deps Backend dependencies.
 * @param {AbortSignal} signal Request deadline signal.
 * @return {Promise<void>} Resolves when allowed.
 */
async function requireAccess(uid, data, deps, signal) {
  let allowed;
  try {
    allowed = await awaitAuthorization(Promise.resolve().then(() => {
      checkDeadline(signal);
      return deps.authorize({
        uid, feature: data.feature, language: data.language,
      });
    }), signal);
  } catch (error) {
    console.error("Premium authorization verification failed", {
      errorName: error.name || "Error",
      errorMessage: (error.message || "").substring(0, 200),
      feature: data ? data.feature : undefined,
    });
    checkDeadline(signal);
    throw new GatewayError("unavailable", "Premium verification unavailable.");
  }
  checkDeadline(signal);
  if (!allowed) {
    throw new GatewayError(
        "permission-denied", "An active Premium subscription is required.",
    );
  }
}

/**
 * Executes validated AI work with deadline checks and quota recovery.
 * @param {Object} request Callable request.
 * @param {Object} deps Trusted backend dependencies, never client options.
 * @return {Promise<Object>} Validated AI result.
 */
async function handlePremiumGateway(request, deps) {
  const controller = new AbortController();
  const {signal} = controller;
  const duration = deps.deadlineMs ?? 55000;
  if (!Number.isInteger(duration) || duration < 1 || duration > 55000) {
    throw new GatewayError("internal", "Invalid server deadline.");
  }
  const deadline = setTimeout(() => controller.abort(), duration);
  try {
    const uid = request.auth?.uid;
    if (typeof uid !== "string" || !uid.trim() || uid.includes("/") ||
        uid.length > 256) {
      throw new GatewayError("unauthenticated", "Sign-in required.");
    }
    const data = request.data;
    validatePremiumRequest(data);
    if (typeof deps.geminiApiKey !== "string" ||
        !deps.geminiApiKey.trim()) {
      throw new GatewayError(
          "failed-precondition", "AI service not configured.",
      );
    }
    await requireAccess(uid, data, deps, signal);
    const operation = data.operation ??
        (data.feature === "babyNames" ? "generateNames" : "");
    // Build before reservation: prompt errors must not consume quota.
    let prompt;
    try {
      prompt = buildPrompt(data.feature, operation, data.input, data.language);
    } catch (error) {
      throw new GatewayError("internal", "AI prompt configuration failed.");
    }
    if (!prompt) {
      throw new GatewayError("invalid-argument", "Unsupported AI operation.");
    }
    checkDeadline(signal);
    let reservation;
    try {
      // Do not race a transaction against a timer: a late commit could
      // otherwise leave a reservation without a known refund token.
      reservation = await deps.quota.reserveAiRequest({
        db: deps.db, uid, language: data.language, nowMs: deps.now(),
      });
    } catch (error) {
      console.error("AI QUOTA RESERVATION FAILED:", {
        name: error?.name,
        code: error?.code,
        message: error?.message,
        stack: error?.stack,
      });
      checkDeadline(signal);
      throw new GatewayError("unavailable", "Quota service unavailable.");
    }
    if (!reservation.allowed) {
      checkDeadline(signal);
      throw new GatewayError("resource-exhausted", reservation.reason);
    }
    try {
      // A reservation that commits late is refunded, without invoking AI.
      checkDeadline(signal);
      const raw = await deps.ai.generateGeminiResponse({
        apiKey: deps.geminiApiKey, prompt, media: data.input.media,
        jsonMode: true, temperature: 0.7, signal,
      });
      checkDeadline(signal);
      let result;
      try {
        result = JSON.parse(raw);
        validateAiResponse(data.feature, operation, result);
      } catch (error) {
        if (error instanceof GatewayError) throw error;
        throw new GatewayError(
            "internal", "AI returned invalid JSON structure.",
        );
      }
      checkDeadline(signal);
      const finished = await deps.quota.finishAiRequest({
        db: deps.db, uid, token: reservation.token,
      });
      if (finished !== true) {
        throw new GatewayError("unavailable", "Quota finalization failed.");
      }
      return {result};
    } catch (error) {
      console.error("PREMIUM AI ORIGINAL ERROR:", {
        name: error?.name,
        code: error?.code,
        message: error?.message,
        stack: error?.stack,
        feature: data.feature,
        operation,
        language: data.language,
      });

      let refunded = false;
      try {
        refunded = await deps.quota.refundAiRequest({
          db: deps.db, uid, token: reservation.token, nowMs: deps.now(),
        });
      } catch (refundError) {
        console.error("Premium AI quota recovery unavailable", {
          feature: data.feature, operation,
        });
      }
      if (refunded !== true) {
        throw new GatewayError("unavailable", "AI quota recovery failed.");
      }
      checkDeadline(signal);
      if (error instanceof GatewayError) throw error;
      throw new GatewayError("unavailable", "AI processing failed.");
    }
  } finally {
    clearTimeout(deadline);
  }
}

module.exports = {handlePremiumGateway};
