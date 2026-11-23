"use strict";

/**
 * Server-side prompt registry for all 9 features / 13 operations.
 * Enforces strict JSON output and includes user safety data like allergies.
 */
const prompts = {
  babyNames: {
    generateNames: (input, language) => {
      const langName = language === "sq" ? "Albanian" : "English";
      return `You are a baby name expert. Generate 10 unique baby names ba\
sed on:
- Gender: ${input.gender}, Style: ${input.style}, Origin: ${input.origin}
- Meanings: ${input.meanings.join(", ")}
${input.motherPreferences ? `- Mother: ${input.motherPreferences}` : ""}
${input.fatherPreferences ? `- Father: ${input.fatherPreferences}` : ""}

Return ONLY a JSON array of objects. Language: ${langName}
Structure: [{"name": "...", "meaning": "...", "origin": "...\
", "gender": "...", "pronunciation": "...", "popularity": ".\
..", "why_choose_this_name": "..."}]`;
    },
  },
  babyShopping: {
    analyzeProduct: (input, language) => {
      const langName = language === "sq" ? "Albanian" : "English";
      return `Analyze this baby product. Info: ${input.manualInfo || "none"}.
Return ONLY a JSON object in ${langName}.
Structure: {"productName": "...", "category": "...", "recomm\
endedAge": "...", "rating": "safe/cautious/attention", "summ\
ary": "...", "positivePoints": ["..."], "thingsToCheck": [".\
.."], "doctorQuestions": ["..."]}`;
    },
  },
  moodTracker: {
    getAIEmotionalSupport: (input, language) => {
      const langName = language === "sq" ? "Albanian" : "English";
      const hist = input.history.map((e) => `${e.mood}: ${e.notes}`).join("; ");
      return `Compassionate assistant for pregnant\
 mother (Week ${input.pregnancyWeek}).
History: ${hist}. Current: "${input.currentNotes}".
Return ONLY a JSON object in ${langName}.
Structure: {"supportMessage": "...", "reflectionQuestion": "\
...", "selfCareActivity": "...", "safetyNote": "..."}`;
    },
  },
  nutritionCoach: {
    getDailyPlan: (input, language) => {
      const langName = language === "sq" ? "Albanian" : "English";
      const p = input.profile;
      return `Nutrition plan for ${p.pregnancyWeek ?
    `week ${p.pregnancyWeek}` : `postpartum month ${p.babyAgeMonths}`}.
Weight: ${p.weight}kg, Activity: ${p.activityLevel}.
Preferences: ${p.preferences.join(",")}.
CRITICAL - Respect Allergies: ${p.allergies.join(
      ",")}. Restrictions: ${p.restrictions.join(",")}.
Return ONLY a JSON object in ${langName}.
Structure: {"dailyPlan": "...", "meals": [{"type": "...", "n\
ame": "...", "description": "...", "ingredients": ["..."]}],\
 "snacks": ["..."], "hydrationTips": ["..."]}`;
    },
    analyzeFood: (input, language) => {
      const langName = language === "sq" ? "Albanian" : "English";
      return `Analyze food image for week ${input.week || "any"}.
CRITICAL - The user has these allergies: ${input.profile?.allergies?.join(
      ",") || "none"}.
Return ONLY a JSON object in ${langName}.
Structure: {"foodName": "...", "nutritionalValue": "...", "s\
uitability": "...", "advice": "..."}`;
    },
    generateRecipe: (input, language) => {
      const langName = language === "sq" ? "Albanian" : "English";
      const p = input.profile;
      return `Recipe using: ${input.ingredients.join(",")}.
For a mother ${p.pregnancyWeek ? `in week ${p.pregnancyWeek}` : "postpartum"}.
CRITICAL - Respect Allergies: ${p.allergies.join(
      ",")}. Restrictions: ${p.restrictions.join(",")}.
Return ONLY a JSON object in ${langName}.
Structure: {"title": "...", "preparationTime": "...", "ingre\
dients": ["..."], "steps": ["..."], "nutritionBenefits": "..\
."}`;
    },
  },
  pregnancyScan: {
    analyzeDocument: (input, language) => {
      const langName = language === "sq" ? "Albanian" : "English";
      return `Medical assistant analyzing report (\
Week ${input.pregnancyWeek}). Age: ${input.userAge || "N/A"}.
Return ONLY a JSON object in ${langName}.
Structure: {"summary": "...", "importantPoints": ["..."], "e\
xplainedValues": [{"name": "...", "value": "...", "explanati\
on": "..."}], "attentionPoints": ["..."], "doctorQuestions":\
 ["..."]}`;
    },
  },
  hospitalBag: {
    generateChecklist: (input, language) => {
      const langName = language === "sq" ? "Albanian" : "English";
      return `Hospital bag checklist (Week\
 ${input.pregnancyWeek}). Type: ${input.deliveryType}, Season: ${input.season}.
Return ONLY a JSON object in ${langName}.
Structure: {"categories": [{"title": "...", "items": [{"name\
": "...", "description": "...", "priority": "...", "isComple\
ted": false}]}]}`;
    },
  },
  dailyCoach: {
    generateDailyAdvice: (input, language) => {
      const langName = language === "sq" ? "Albanian" : "English";
      return `Daily advice for pregnancy week ${input.week}.
Return ONLY a JSON object in ${langName}.
Structure: {"babyDevelopment": "...", "motherTip": "...", "f\
oodRecommendation": "...", "activityAdvice": "...", "motivat\
ionalMessage": "..."}`;
    },
  },
  pregnancyJourney: {
    generateJourneyStory: (input, language) => {
      const langName = language === "sq" ? "Albanian" : "English";
      const mems = input.memories.map(
          (m) => `W${m.pregnancyWeek}: ${m.description}`).join("; ");
      return `Journey story for ${input.userName || "Mom"} from: ${mems}.
Return ONLY a JSON object in ${langName}.
Structure: {"title": "...", "story": "...", "weeklyHighlight\
s": ["..."], "emotionalMoments": ["..."], "captions": ["..."\
]}`;
    },
  },
  memoryBook: {
    analyzeMemoryPhoto: (input, language) => {
      const langName = language === "sq" ? "Albanian" : "English";
      return `Poetic memory from photo. Return ONL\
Y a JSON object in ${langName}.
Structure: {"memoryText": "..."}`;
    },
    generateMemoryContent: (input, language) => {
      const langName = language === "sq" ? "Albanian" : "English";
      return `Poetic memory from: \
"${input.description}". Return ONLY a JSON object in ${langName}.
Structure: {"memoryText": "..."}`;
    },
    generateStory: (input, language) => {
      const langName = language === "sq" ? "Albanian" : "English";
      const mems = input.memories.map((m) => m.title).join(", ");
      return `Story from memories:\
 ${mems}. Return ONLY a JSON object in ${langName}.
Structure: {"story": "..."}`;
    },
  },
};
/**
 * buildPrompt helper.
 * @param {*} feature Input value.
 * @param {*} operation Input value.
 * @param {*} input Input value.
 * @param {*} language Input value.
 * @return {*} Helper result.
 */
function buildPrompt(feature, operation, input, language) {
  const f = prompts[feature];
  if (!f) return null;
  const op = operation || (feature === "babyNames" ? "generateNames" :
    Object.keys(f)[0]);
  const builder = f[op];
  return typeof builder === "function" ? builder(input, language) : null;
}
module.exports = {
  buildPrompt,
};
