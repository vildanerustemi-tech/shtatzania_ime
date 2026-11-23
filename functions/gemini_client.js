"use strict";

const {
  GoogleGenAI,
} = require("@google/genai");
const MODEL = "gemini-2.5-flash";
const MAX_PROMPT_LENGTH = 12000;
const DEFAULT_OUTPUT_TOKENS = 4096;

/**
 * Generates a response using Gemini 2.5 Flash via @google/genai SDK.
 * Supports multimodal input (media) and real request cancellation via
 * AbortSignal.
 *
 * @param {Object} options Generation options.
 * @param {string} options.apiKey Server-side Gemini API key.
 * @param {string} options.prompt Prompt text.
 * @param {Object} [options.media] Optional multimodal {mimeType, data}.
 * @param {boolean} [options.jsonMode=false] Request JSON output.
 * @param {number} [options.maxOutputTokens=1024] Limit output length.
 * @param {number} [options.temperature=0.7] Sampling temperature.
 * @param {AbortSignal} options.signal AbortSignal to cancel the request.
 * @return {Promise<string>} Generated text content.
 */
/**
 * generateGeminiResponse helper.
 * @param {*} undefined Input value.
 * @return {*} Helper result.
 */
async function generateGeminiResponse({
  apiKey,
  prompt,
  media,
  jsonMode = false,
  maxOutputTokens = DEFAULT_OUTPUT_TOKENS,
  temperature = 0.7,
  signal,
}) {
  if (typeof apiKey !== "string" || !apiKey.trim()) {
    throw new Error("Gemini API key is not configured.");
  }
  if (typeof prompt !== "string" || !prompt.trim() ||
    prompt.length > MAX_PROMPT_LENGTH) {
    throw new Error("Invalid Gemini prompt.");
  }
  const client = new GoogleGenAI({
    apiKey,
  });
  const parts = [{
    text: prompt,
  }];
  if (media && media.mimeType && media.data) {
    parts.push({
      inlineData: {
        mimeType: media.mimeType,
        data: media.data,
      },
    });
  }

  // Cancellation is supplied through config.abortSignal.
  const response = await client.models.generateContent({
    model: MODEL,
    contents: [{
      role: "user",
      parts: parts,
    }],
    config: {
      abortSignal: signal,
      maxOutputTokens,
      temperature,
      ...(jsonMode ? {
        responseMimeType: "application/json",
        thinkingConfig: {
          thinkingBudget: 0,
        },
      } : {}),
    },
  });
  const candidate = response.candidates?.[0];
  const text = response.text;

  console.info("GEMINI RESPONSE DIAGNOSTICS:", {
    model: response.modelVersion || MODEL,
    finishReason: candidate?.finishReason || null,
    finishMessage: candidate?.finishMessage || null,
    tokenCount: candidate?.tokenCount || null,
    responseLength: typeof text === "string" ? text.length : 0,
    candidateCount: response.candidates?.length || 0,
  });

  if (typeof text !== "string" || !text.trim()) {
    throw new Error("Gemini returned an empty response.");
  }
  return text;
}
module.exports = {
  generateGeminiResponse,
};
