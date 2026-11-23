const {onSchedule} = require("firebase-functions/v2/scheduler");
const {
  onDocumentCreated,
  onDocumentDeleted,
  onDocumentUpdated,
} = require("firebase-functions/v2/firestore");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();

/**
 * Generate simple health tips
 * @param {number} dayOfYear
 * @return {{pregnancy: {title: string, content: string}, baby: {title:
 * string, content: string}}}
 */
function generateTips(dayOfYear) {
  const pregnancyTips = [
    {
      title: "Stay Hydrated",
      content: "Proper hydration supports amniotic fluid " +
        "levels and pregnancy health.",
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
      content: "A few minutes of tummy time daily helps baby " +
        "build neck and shoulder strength.",
    },
    {
      title: "Safe Sleep",
      content: "Always place baby on their back to sleep on a " +
        "firm, flat surface.",
    },
    {
      title: "Vitamin D",
      content: "Breastfed babies often need a daily Vitamin D " +
        "supplement. Check with your pediatrician.",
    },
    {
      title: "Baby's Vision",
      content: "Newborns see best at about 20-30cm away. Get " +
        "close when you smile and talk!",
    },
    {
      title: "Response to Crying",
      content: "You cannot 'spoil' a newborn. Responding to " +
        "their needs builds a secure bond.",
    },
    {
      title: "Skin-to-Skin",
      content: "Kangaroo care helps regulate baby's " +
        "temperature and heart rate.",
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

/**
 * Normalizes a string for search (lowercase and trimmed)
 * @param {string} name
 * @return {string}
 */
function normalizeName(name) {
  return (name || "").toLowerCase().trim();
}

/**
 * Path to the forum author index
 */
const AUTHOR_INDEX_PATH = "forum_metadata/authors/index";

/**
 * Triggered when a new forum post is created.
 * Increments the author's post count and updates the forum_authors collection.
 */
exports.onForumPostCreated = onDocumentCreated("forum_posts/{postId}",
    async (event) => {
      const postData = event.data.data();
      const postId = event.params.postId;
      const userId = postData.userId;

      if (!userId) return null;

      const authorRef = db.collection(AUTHOR_INDEX_PATH).doc(userId);
      const userRef = db.collection("users").doc(userId);
      const postTrackingRef = authorRef.collection("tracked_posts").doc(postId);

      try {
        await db.runTransaction(async (transaction) => {
          const trackingDoc = await transaction.get(postTrackingRef);

          // Idempotency check: If this post was already tracked (created or
          // deleted), do nothing.
          if (trackingDoc.exists) {
            return;
          }

          const authorDoc = await transaction.get(authorRef);
          const userDoc = await transaction.get(userRef);
          const userData = userDoc.data() || {};

          const displayName = userData.fullName ||
        userData.displayName ||
        postData.userName ||
        "Përdorues";
          const photoUrl = userData.photoUrl || postData.userPhotoUrl || null;

          if (!authorDoc.exists) {
            // Create new author record
            transaction.set(authorRef, {
              userId: userId,
              displayName: displayName,
              normalizedName: normalizeName(displayName),
              photoUrl: photoUrl,
              activePostCount: 1,
              updatedAt: admin.firestore.FieldValue.serverTimestamp(),
            });
          } else {
            // Update existing author record
            transaction.update(authorRef, {
              activePostCount: admin.firestore.FieldValue.increment(1),
              updatedAt: admin.firestore.FieldValue.serverTimestamp(),
              displayName: displayName,
              normalizedName: normalizeName(displayName),
              photoUrl: photoUrl,
            });
          }

          // Mark post as tracked to prevent double-counting or resurrection
          transaction.set(postTrackingRef, {
            action: "created",
            timestamp: admin.firestore.FieldValue.serverTimestamp(),
          });
        });
      } catch (error) {
        console.error("Error in onForumPostCreated:", error);
      }
      return null;
    });

/**
 * Triggered when a forum post is deleted.
 * Decrements the author's post count and removes the author from
 * forum_authors if no posts remain.
 */
exports.onForumPostDeleted = onDocumentDeleted("forum_posts/{postId}",
    async (event) => {
      const postData = event.data.data();
      const postId = event.params.postId;
      const userId = postData.userId;

      if (!userId) return null;

      const authorRef = db.collection(AUTHOR_INDEX_PATH).doc(userId);
      const postTrackingRef = authorRef.collection("tracked_posts").doc(postId);

      try {
        await db.runTransaction(async (transaction) => {
          const trackingDoc = await transaction.get(postTrackingRef);

          // If tracking doc exists and was already marked as deleted,
          // do nothing.
          if (trackingDoc.exists && trackingDoc.data().action === "deleted") {
            return;
          }

          const authorDoc = await transaction.get(authorRef);
          const isAlreadyCounted = trackingDoc.exists &&
        trackingDoc.data().action === "created";

          if (isAlreadyCounted && authorDoc.exists) {
            const currentCount = authorDoc.data().activePostCount || 0;

            if (currentCount <= 1) {
              transaction.delete(authorRef);
            } else {
              transaction.update(authorRef, {
                activePostCount: admin.firestore.FieldValue.increment(-1),
                updatedAt: admin.firestore.FieldValue.serverTimestamp(),
              });
            }
          }

          // Mark post as deleted (tombstone) to prevent double-decrement or
          // delayed-creation resurrection
          transaction.set(postTrackingRef, {
            action: "deleted",
            timestamp: admin.firestore.FieldValue.serverTimestamp(),
          });
        });
      } catch (error) {
        console.error("Error in onForumPostDeleted:", error);
      }
      return null;
    });

/**
 * Triggered when a user profile is updated.
 * Syncs the changes to the forum_authors collection if the user is an active
 * author.
 */
exports.onUserProfileUpdated = onDocumentUpdated("users/{userId}",
    async (event) => {
      const beforeData = event.data.before.data();
      const afterData = event.data.after.data();
      const userId = event.params.userId;

      const nameChanged = beforeData.fullName !== afterData.fullName ||
                      beforeData.displayName !== afterData.displayName;
      const photoChanged = beforeData.photoUrl !== afterData.photoUrl;

      if (!nameChanged && !photoChanged) return null;

      const authorRef = db.collection(AUTHOR_INDEX_PATH).doc(userId);
      const authorDoc = await authorRef.get();

      // If user is not an active forum author, no need to sync
      if (!authorDoc.exists) return null;

      const newName = afterData.fullName ||
          afterData.displayName || "Përdorues";

      return authorRef.update({
        displayName: newName,
        normalizedName: normalizeName(newName),
        photoUrl: afterData.photoUrl || null,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    });

// Premium AI gateway - inactive until server-side authorization is complete.
exports.premiumAiGateway = require("./premium_ai_gateway").premiumAiGateway;
