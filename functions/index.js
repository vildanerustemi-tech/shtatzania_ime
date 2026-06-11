const {onSchedule} = require("firebase-functions/v2/scheduler");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();

/**
 * Generate simple health tips
 * @param {number} dayOfYear
 * @return {{pregnancy: {title: string, content: string}, baby: {title: string, content: string}}}
 */
function generateTips(dayOfYear) {
  const pregnancyTips = [
    {
      title: "Stay Hydrated",
      content: "Proper hydration supports amniotic fluid levels and pregnancy health.",
    },
    {
      title: "Balanced Nutrition",
      content: "Eat fruits, vegetables, protein, and iron-rich foods daily.",
    },
    {
      title: "Daily Movement",
      content: "Light walking improves circulation and reduces discomfort.",
    },
    {
      title: "Rest Matters",
      content: "Good sleep supports both mother and baby development.",
    },
    {
      title: "Prenatal Vitamins",
      content: "Folic acid and iron are essential for fetal growth.",
    },
    {
      title: "Mental Wellbeing",
      content: "Relaxation and breathing exercises reduce stress levels.",
    },
  ];

  const babyTips = [
    {
      title: "Tummy Time",
      content: "A few minutes of tummy time daily helps baby build neck and shoulder strength.",
    },
    {
      title: "Safe Sleep",
      content: "Always place baby on their back to sleep on a firm, flat surface.",
    },
    {
      title: "Vitamin D",
      content: "Breastfed babies often need a daily Vitamin D supplement. Check with your pediatrician.",
    },
    {
      title: "Baby's Vision",
      content: "Newborns see best at about 20-30cm away. Get close when you smile and talk!",
    },
    {
      title: "Response to Crying",
      content: "You cannot 'spoil' a newborn. Responding to their needs builds a secure bond.",
    },
    {
      title: "Skin-to-Skin",
      content: "Kangaroo care helps regulate baby's temperature and heart rate.",
    },
  ];

  return {
    pregnancy: pregnancyTips[dayOfYear % pregnancyTips.length],
    baby: babyTips[dayOfYear % babyTips.length],
  };
}

/**
 * Runs daily at midnight (Europe/Bucharest)
 */
exports.generateDailyWHOTip = onSchedule(
    {
      schedule: "0 0 * * *",
      timeZone: "Europe/Bucharest",
    },
    async () => {
      const now = new Date();

      const start = new Date(now.getFullYear(), 0, 0);
      const diff = now - start;
      const oneDay = 1000 * 60 * 60 * 24;
      const dayOfYear = Math.floor(diff / oneDay);

      const tips = generateTips(dayOfYear);

      const month = String(now.getMonth() + 1).padStart(2, "0");
      const day = String(now.getDate()).padStart(2, "0");
      const docId = `${month}-${day}`;

      const docRef = db.collection("health-events").doc(docId);

      await docRef.set({
        pregnancyTip: tips.pregnancy,
        babyTip: tips.baby,
        // For backwards compatibility
        title: tips.pregnancy.title,
        content: tips.pregnancy.content,
        category: "WHO Daily Tip",
        source: "Auto Generated",
        isActive: true,
        date: docId,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      }, {merge: true});

      return null;
    },
);
