"use strict";

const assert = require("node:assert/strict");
const {
  test,
} = require("node:test");
const {
  handlePremiumGateway,
} = require("./premium_gateway_core");

/** PNG test fixture */
const VALID_IMAGE =
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR" +
    "42mP8/x8AAwMCAO+jRZkAAAAASUVORK5CYII=";

/** Valid PDF base64 signature */
const VALID_PDF = "JVBERi0xLjEK";

/**
 * Creates dependencies with traceable side effects and simulated AI.
 */
/**
 * fixture helper.
 * @param {*} state Input value.
 * @return {*} Helper result.
 */
function fixture(state = {}) {
  const calls = [];
  const responses = {
    "babyNames/generateNames": [{
      name: "Arber",
      meaning: "I lirë",
    }],
    "babyShopping/analyzeProduct": {
      productName: "X",
      rating: "safe",
      summary: "Y",
      positivePoints: [],
      doctorQuestions: [],
    },
    "moodTracker/getAIEmotionalSupport": {
      supportMessage: "S",
      reflectionQuestion: "Q",
    },
    "nutritionCoach/getDailyPlan": {
      dailyPlan: "P",
      meals: [],
      hydrationTips: [],
    },
    "nutritionCoach/analyzeFood": {
      foodName: "F",
      nutritionalValue: "V",
    },
    "nutritionCoach/generateRecipe": {
      title: "R",
      ingredients: [],
      steps: [],
    },
    "pregnancyScan/analyzeDocument": {
      summary: "S",
      explainedValues: [],
      doctorQuestions: [],
    },
    "hospitalBag/generateChecklist": {
      categories: [],
    },
    "dailyCoach/generateDailyAdvice": {
      babyDevelopment: "D",
      motherTip: "T",
      motivationalMessage: "M",
    },
    "pregnancyJourney/generateJourneyStory": {
      title: "T",
      story: "S",
      weeklyHighlights: [],
    },
    "memoryBook/analyzeMemoryPhoto": {
      memoryText: "M",
    },
    "memoryBook/generateMemoryContent": {
      memoryText: "M",
    },
    "memoryBook/generateStory": {
      story: "S",
    },
  };
  return {
    calls,
    db: {},
    now: () => 1000,
    geminiApiKey: "fake-key",
    authorize: async (input) => {
      calls.push(["auth", input]);
      return true;
    },
    quota: {
      reserveAiRequest: async (input) => {
        calls.push(["reserve", input]);
        return {
          allowed: true,
          token: "lease-123",
        };
      },
      finishAiRequest: async (input) => {
        calls.push(["finish", input]);
        return true;
      },
      refundAiRequest: async (input) => {
        calls.push(["refund", input]);
        return true;
      },
    },
    ai: {
      generateGeminiResponse: async (opts) => {
        calls.push(["gemini", opts]);
        if (state.hang) {
          return new Promise((_, reject) => {
            opts.signal.addEventListener("abort", () => {
              const err = new Error("Aborted");
              err.name = "AbortError";
              reject(err);
            });
          });
        }
        const p = opts.prompt || "";
        let opKey;
        if (p.includes("baby name expert")) {
          opKey =
    "babyNames/generateNames";
        } else if (p.includes(
            "Analyze this baby product")) opKey = "babyShopping/analyzeProduct";
        else if (p.includes("Compassionate assistant")) {
          opKey =
    "moodTracker/getAIEmotionalSupport";
        } else if (p.includes(
            "Nutrition plan")) opKey = "nutritionCoach/getDailyPlan"; else if (
          p.includes("Analyze food image")) {
          opKey =
    "nutritionCoach/analyzeFood";
        } else if (p.includes(
            "Recipe using:")) opKey = "nutritionCoach/generateRecipe"; else if (
          p.includes("Medical assistant analyzing report")) {
          opKey =
    "pregnancyScan/analyzeDocument";
        } else if (p.includes(
            "Hospital bag checklist")) opKey = "hospitalBag/generateChecklist";
        else if (p.includes("Daily advice for pregnancy")) {
          opKey =
    "dailyCoach/generateDailyAdvice";
        } else if (p.includes(
            "Journey story for")) {
          opKey = "pregnancyJourney/generateJourneyStory";
        } else if (p.includes("Poetic memory from photo")) {
          opKey =
    "memoryBook/analyzeMemoryPhoto";
        } else if (p.includes(
            "Poetic memory from:")) opKey = "memoryBook/generateMemoryContent";
        else if (p.includes("Story from memories:")) {
          opKey =
    "memoryBook/generateStory";
        }
        return state.nextResult || JSON.stringify(responses[opKey] || {});
      },
    },
  };
}
/**
 * request helper.
 * @param {*} feature Input value.
 * @param {*} operation Input value.
 * @return {*} Helper result.
 */
function request(feature, operation) {
  const profile = {
    pregnancyWeek: 20,
    activityLevel: "active",
    preferences: [],
    allergies: [],
    restrictions: [],
  };
  const inputs = {
    babyNames: {
      generateNames: {
        gender: "djalë",
        style: "Modern",
        origin: "Shqiptar",
        meanings: ["trim"],
      },
    },
    babyShopping: {
      analyzeProduct: {
        media: {
          mimeType: "image/png",
          data: VALID_IMAGE,
        },
        manualInfo: "Bio",
      },
    },
    moodTracker: {
      getAIEmotionalSupport: {
        history: [{
          mood: "happy",
          notes: "x",
        }],
        currentNotes: "Tired",
        pregnancyWeek: 20,
      },
    },
    nutritionCoach: {
      getDailyPlan: {
        profile,
      },
      analyzeFood: {
        media: {
          mimeType: "image/png",
          data: VALID_IMAGE,
        },
        week: 12,
        profile,
      },
      generateRecipe: {
        ingredients: ["carrot"],
        profile,
      },
    },
    pregnancyScan: {
      analyzeDocument: {
        media: {
          mimeType: "application/pdf",
          data: VALID_PDF,
        },
        pregnancyWeek: 30,
      },
    },
    hospitalBag: {
      generateChecklist: {
        pregnancyWeek: 32,
        deliveryType: "natyral",
        season: "dimër",
        babyGender: "vajzë",
        hospitalStay: "2 ditë",
      },
    },
    dailyCoach: {
      generateDailyAdvice: {
        week: 24,
      },
    },
    pregnancyJourney: {
      generateJourneyStory: {
        memories: [{
          pregnancyWeek: 10,
          type: "scan",
          description: "First",
        }],
        userName: "Ana",
      },
    },
    memoryBook: {
      analyzeMemoryPhoto: {
        media: {
          mimeType: "image/png",
          data: VALID_IMAGE,
        },
      },
      generateMemoryContent: {
        description: "Smile",
      },
      generateStory: {
        memories: [{
          title: "Scan",
          description: "First",
        }],
      },
    },
  };
  return {
    auth: {
      uid: "user-123",
    },
    data: {
      feature,
      operation,
      language: "sq",
      input: inputs[feature][operation],
    },
  };
}
test("Success flow: auth -> reserve -> gemini -> finish", async () => {
  const deps = fixture();
  const res = await handlePremiumGateway(request("babyShopping",
      "analyzeProduct"), deps);
  assert.equal(res.result.productName, "X");
  assert.deepEqual(deps.calls.map((c) => c[0]), ["auth", "reserve",
    "gemini", "finish"]);
});
test("Hanging Gemini: verifies real AbortSignal and refund", async () => {
  const state = {
    hang: true,
  };
  const deps = fixture(state);
  const originalSetTimeout = global.setTimeout;
  global.setTimeout = (fn, ms) => originalSetTimeout(fn, ms === 26000 ?
    10 : ms);
  try {
    await assert.rejects(handlePremiumGateway(request("babyNames",
        "generateNames"), deps), {
      code: "deadline-exceeded",
    });
    const geminiCall = deps.calls.find((c) => c[0] === "gemini");
    assert.ok(geminiCall, "Gemini should have started");
    assert.ok(geminiCall[1].signal.aborted,
        "Signal must be aborted by deadline");
    assert.ok(
        deps.calls.some((c) => c[0] === "refund"),
        "Refund must be called",
    );
  } finally {
    global.setTimeout = originalSetTimeout;
  }
});
test("Structure Error: refund if AI returns invalid JSON structure",
    async () => {
      const state = {
        nextResult: JSON.stringify({
          wrong: "data",
        }),
      };
      const deps = fixture(state);
      await assert.rejects(handlePremiumGateway(request("babyShopping",
          "analyzeProduct"), deps), {
        code: "internal",
        message: "AI missing mandatory field: productName",
      });
      assert.deepEqual(deps.calls.map((c) => c[0]), ["auth", "reserve",
        "gemini", "refund"]);
    });
test("All 13 operations contract validation", async () => {
  const ops = [["babyNames", "generateNames"], ["babyShopping",
    "analyzeProduct"], ["moodTracker", "getAIEmotionalSupport"], [
    "nutritionCoach", "getDailyPlan"], ["nutritionCoach", "analyzeFood"],
  ["nutritionCoach", "generateRecipe"], ["pregnancyScan",
    "analyzeDocument"], ["hospitalBag", "generateChecklist"], [
    "dailyCoach", "generateDailyAdvice"], ["pregnancyJourney",
    "generateJourneyStory"], ["memoryBook", "analyzeMemoryPhoto"], [
    "memoryBook", "generateMemoryContent"], ["memoryBook", "generateStory"]];
  for (const [f, o] of ops) {
    const deps = fixture();
    const res = await handlePremiumGateway(request(f, o), deps);
    assert.ok(res.result, `Result missing for ${f}/${o}`);
    if (f === "babyNames") assert.ok(Array.isArray(res.result));
    else assert.equal(typeof res.result, "object");
  }
});
