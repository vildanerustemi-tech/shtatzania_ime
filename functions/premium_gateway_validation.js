"use strict";

const {
  GatewayError,
} = require("./premium_gateway_error");
const {
  PREMIUM_FEATURES,
} = require("./premium_access");
const MAX_MEDIA_BYTES = 4 * 1024 * 1024;

/**
 * Rejects a malformed request without logging personal content.
 */
/**
 * invalid helper.
 * @param {*} msg Input value.
 * @return {void} No return value.
 */
function invalid(msg = "Invalid AI request fields.") {
  throw new GatewayError("invalid-argument", msg);
}

/**
 * Builds a bounded text validator.
 */
/**
 * text helper.
 * @param {*} max Input value.
 * @param {*} empty Input value.
 * @return {*} Helper result.
 */
function text(max, empty = false) {
  return (value) => {
    if (typeof value !== "string" || value.length > max || !empty &&
    !value.trim()) invalid();
  };
}

/**
 * Builds a bounded numeric validator.
 */
/**
 * number helper.
 * @param {*} min Input value.
 * @param {*} max Input value.
 * @param {*} integer Input value.
 * @return {*} Helper result.
 */
function number(min, max, integer = false) {
  return (value) => {
    if (typeof value !== "number" || !Number.isFinite(value) ||
    value < min || value > max || integer && !Number.isInteger(
        value)) invalid();
  };
}

/**
 * Builds an optional nullable field validator.
 */
/**
 * optional helper.
 * @param {*} validate Input value.
 * @return {*} Helper result.
 */
function optional(validate) {
  return (value) => {
    if (value !== undefined && value !== null) validate(value);
  };
}

/**
 * Builds a bounded list validator.
 */
/**
 * list helper.
 * @param {*} validate Input value.
 * @param {*} max Input value.
 * @return {*} Helper result.
 */
function list(validate, max) {
  return (value) => {
    if (!Array.isArray(value) || value.length > max) invalid();
    value.forEach(validate);
  };
}

/**
 * Builds a strict object validator; unknown keys are rejected.
 */
/**
 * object helper.
 * @param {*} shape Input value.
 * @return {*} Helper result.
 */
function object(shape) {
  return (value) => {
    if (!value || typeof value !== "object" || Array.isArray(value) ||
    Object.keys(value).some((key) => !Object.hasOwn(shape, key))) {
      invalid();
    }
    for (const [key, validate] of Object.entries(shape)) {
      validate(value[key]);
    }
  };
}

/**
 * Validates inline media.
 */
/**
 * media helper.
 * @param {*} value Input value.
 * @param {*} pdf Input value.
 * @return {void} No return value.
 */
function media(value, pdf = false) {
  object({
    mimeType: text(30),
    data: text(Math.ceil(MAX_MEDIA_BYTES / 3) * 4),
  })(value);
  const {
    mimeType,
    data,
  } = value;
  if (data.length % 4 !== 0 || !/^[A-Za-z0-9+/]*={0,2}$/.test(data)) {
    invalid();
  }
  const bytes = Buffer.from(data, "base64");
  if (!bytes.length || bytes.length > MAX_MEDIA_BYTES || bytes.toString(
      "base64") !== data) invalid();
  const hex = bytes.subarray(0, 12).toString("hex");
  const matches = {
    "image/jpeg": hex.startsWith("ffd8ff"),
    "image/png": hex.startsWith("89504e470d0a1a0a"),
    "image/webp": bytes.subarray(0, 4).toString() === "RIFF" &&
    bytes.subarray(8, 12).toString() === "WEBP",
    "application/pdf": pdf && bytes.subarray(0, 5).toString() === "%PDF-",
  };
  if (!Object.hasOwn(matches, mimeType) || !matches[mimeType]) invalid();
}
const week = number(0, 45, true);
const smallList = list(text(500), 100);
const profile = object({
  pregnancyWeek: optional(week),
  babyAgeMonths: optional(number(0, 120, true)),
  height: optional(number(50, 250)),
  weight: optional(number(20, 500)),
  activityLevel: text(100),
  preferences: smallList,
  allergies: smallList,
  restrictions: smallList,
});
const image = (value) => media(value);
const document = (value) => media(value, true);
const schemas = Object.freeze({
  babyNames: {
    generateNames: object({
      gender: (v) => {
        if (!["djalë", "vajzë", "uniseks"].includes(v)) invalid();
      },
      style: text(100),
      origin: text(100),
      meanings: list(text(100), 10),
      motherPreferences: optional(text(500)),
      fatherPreferences: optional(text(500)),
    }),
  },
  babyShopping: {
    analyzeProduct: object({
      media: image,
      manualInfo: optional(text(2000)),
    }),
  },
  moodTracker: {
    getAIEmotionalSupport: object({
      history: list(object({
        mood: text(100),
        notes: text(5000, true),
      }), 10),
      currentNotes: text(5000, true),
      pregnancyWeek: week,
    }),
  },
  nutritionCoach: {
    getDailyPlan: object({
      profile,
    }),
    analyzeFood: object({
      media: image,
      week: optional(week),
      profile: optional(profile),
    }),
    generateRecipe: object({
      ingredients: list(text(200), 50),
      profile,
    }),
  },
  pregnancyScan: {
    analyzeDocument: object({
      media: document,
      pregnancyWeek: week,
      userAge: optional(text(20)),
    }),
  },
  hospitalBag: {
    generateChecklist: object({
      pregnancyWeek: week,
      deliveryType: text(200),
      season: text(200),
      babyGender: text(100),
      hospitalStay: text(200),
    }),
  },
  dailyCoach: {
    generateDailyAdvice: object({
      week,
    }),
  },
  pregnancyJourney: {
    generateJourneyStory: object({
      memories: list(object({
        pregnancyWeek: week,
        type: text(100),
        description: text(5000, true),
      }), 100),
      userName: optional(text(200)),
    }),
  },
  memoryBook: {
    analyzeMemoryPhoto: object({
      media: image,
    }),
    generateMemoryContent: object({
      description: text(10000),
    }),
    generateStory: object({
      memories: list(object({
        title: text(500, true),
        description: text(5000, true),
      }), 100),
    }),
  },
});

/**
 * Validates a feature-specific request.
 */
/**
 * validatePremiumRequest helper.
 * @param {*} data Input value.
 * @return {void} No return value.
 */
function validatePremiumRequest(data) {
  object({
    feature: text(40),
    language: text(2),
    operation: optional(text(50)),
    input: (value) => {
      if (!value || typeof value !== "object") invalid();
    },
  })(data);
  if (!PREMIUM_FEATURES.has(data.feature) || !["sq", "en"].includes(
      data.language)) invalid();
  const operation = data.operation ?? (data.feature === "babyNames" ?
    "generateNames" : undefined);
  const operations = schemas[data.feature];
  if (!operations || !Object.hasOwn(operations, operation)) invalid();
  operations[operation](data.input);
}

/**
 * Validates AI response structure strictly for each operation.
 */
/**
 * validateAiResponse helper.
 * @param {*} feature Input value.
 * @param {*} operation Input value.
 * @param {*} result Input value.
 * @return {void} No return value.
 */
function validateAiResponse(feature, operation, result) {
  if (result === null || result === undefined) {
    throw new GatewayError("internal", "AI returned null or undefined result.");
  }
  const isArr = Array.isArray(result);
  const op = operation || (feature === "babyNames" ? "generateNames" : "");
  const check = (fields) => {
    if (typeof result !== "object" || isArr) {
      throw new GatewayError("internal", "AI expected an object response.");
    }
    for (const [key, type] of Object.entries(fields)) {
      const val = result[key];
      if (val === undefined || val === null) {
        throw new GatewayError("internal",
            `AI missing mandatory field: ${key}`);
      }
      if (type === "string" && typeof val !== "string") {
        throw new GatewayError("internal", `AI field ${key} must be a string.`);
      }
      if (type === "array" && !Array.isArray(val)) {
        throw new GatewayError("internal", `AI field ${key} must be an array.`);
      }
    }
  };
  switch (`${feature}/${op}`) {
    case "babyNames/generateNames":
      if (!isArr) {
        throw new GatewayError("internal",
            "AI expected array for babyNames.");
      }
      if (result.length === 0) {
        throw new GatewayError("internal",
            "AI returned an empty list of names.");
      }
      result.forEach((item, i) => {
        if (!item || typeof item !== "object" || Array.isArray(item)) {
          throw new GatewayError("internal",
              `AI item ${i} is not a valid object.`);
        }
        if (!item.name || typeof item.name !== "string" ||
    !item.meaning || typeof item.meaning !== "string") {
          throw new GatewayError("internal",
              `AI item ${i} missing name or meaning.`);
        }
      });
      break;
    case "babyShopping/analyzeProduct":
      check({
        productName: "string",
        rating: "string",
        summary: "string",
        positivePoints: "array",
        doctorQuestions: "array",
      });
      break;
    case "moodTracker/getAIEmotionalSupport":
      check({
        supportMessage: "string",
        reflectionQuestion: "string",
      });
      break;
    case "nutritionCoach/getDailyPlan":
      check({
        dailyPlan: "string",
        meals: "array",
        hydrationTips: "array",
      });
      break;
    case "nutritionCoach/analyzeFood":
      check({
        foodName: "string",
        nutritionalValue: "string",
      });
      break;
    case "nutritionCoach/generateRecipe":
      check({
        title: "string",
        ingredients: "array",
        steps: "array",
      });
      break;
    case "pregnancyScan/analyzeDocument":
      check({
        summary: "string",
        explainedValues: "array",
        doctorQuestions: "array",
      });
      break;
    case "hospitalBag/generateChecklist":
      check({
        categories: "array",
      });
      break;
    case "dailyCoach/generateDailyAdvice":
      check({
        babyDevelopment: "string",
        motherTip: "string",
        motivationalMessage: "string",
      });
      break;
    case "pregnancyJourney/generateJourneyStory":
      check({
        title: "string",
        story: "string",
        weeklyHighlights: "array",
      });
      break;
    case "memoryBook/analyzeMemoryPhoto":
    case "memoryBook/generateMemoryContent":
      check({
        memoryText: "string",
      });
      break;
    case "memoryBook/generateStory":
      check({
        story: "string",
      });
      break;
    default:
      if (typeof result !== "object") {
        throw new GatewayError("internal",
            "AI returned invalid response type.");
      }
  }
}
module.exports = {
  validatePremiumRequest,
  validateAiResponse,
  MAX_MEDIA_BYTES,
};
