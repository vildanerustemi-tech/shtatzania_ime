/**
 * Migration script to backfill forum_authors collection
 * from existing forum_posts.
 * This script is idempotent and safe to run alongside active triggers.
 *
 * Usage:
 * 1. Ensure you have service account credentials
 *    or are logged in via Firebase CLI.
 * 2. Run: node backfill_authors.js [--run]
 */

const admin = require("firebase-admin");

// Initialize admin
try {
  admin.initializeApp();
} catch (e) {
  // Already initialized
}

const db = admin.firestore();

/**
 * Normalizes a name for search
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
 * Main migration function
 */
async function backfill() {
  const args = process.argv.slice(2);
  const isDryRun = !args.includes("--run");

  console.log("\n--- Forum Author Backfill Tool ---");
  if (isDryRun) {
    console.log("STATUS: DRY RUN (no writes)");
    console.log("To execute the migration, run with the --run flag.");
  } else {
    console.log("STATUS: PRODUCTION (writing to Firestore)");
    console.log(
        "WARNING: This will modify the " +
        AUTHOR_INDEX_PATH + " collection.",
    );
  }
  console.log("----------------------------------\n");

  const postsCol = db.collection("forum_posts");
  const authorsCol = db.collection(AUTHOR_INDEX_PATH);

  let totalPostsProcessed = 0;
  let authorsCreated = 0;
  let authorsUpdated = 0;
  let postsAlreadyTracked = 0;
  let errors = 0;

  let lastDoc = null;
  const batchSize = 50;
  let hasMore = true;

  try {
    while (hasMore) {
      let query = postsCol
          .orderBy(admin.firestore.FieldPath.documentId())
          .limit(batchSize);
      if (lastDoc) {
        query = query.startAfter(lastDoc);
      }

      const snapshot = await query.get();
      if (snapshot.empty) {
        hasMore = false;
        break;
      }

      console.log(`Processing batch of ${snapshot.docs.length} posts...`);

      for (const postDoc of snapshot.docs) {
        const postData = postDoc.data();
        const postId = postDoc.id;
        const userId = postData.userId;

        if (!userId) {
          console.warn(`[WARN] Post ${postId} has no userId. Skipping.`);
          errors++;
          continue;
        }

        totalPostsProcessed++;

        if (isDryRun) {
          continue;
        }

        try {
          const authorRef = authorsCol.doc(userId);
          const trackingRef = authorRef.collection("tracked_posts").doc(postId);

          await db.runTransaction(async (transaction) => {
            const trackingDoc = await transaction.get(trackingRef);

            if (trackingDoc.exists) {
              postsAlreadyTracked++;
              return;
            }

            const authorDoc = await transaction.get(authorRef);
            const userDoc = await db.collection("users").doc(userId).get();
            const userData = userDoc.data() || {};

            const displayName = userData.fullName ||
                userData.displayName || postData.userName || "Përdorues";
            const photoUrl = userData.photoUrl || postData.userPhotoUrl || null;

            if (!authorDoc.exists) {
              transaction.set(authorRef, {
                userId: userId,
                displayName: displayName,
                normalizedName: normalizeName(displayName),
                photoUrl: photoUrl,
                activePostCount: 1,
                updatedAt: admin.firestore.FieldValue.serverTimestamp(),
              });
              authorsCreated++;
            } else {
              transaction.update(authorRef, {
                activePostCount: admin.firestore.FieldValue.increment(1),
                updatedAt: admin.firestore.FieldValue.serverTimestamp(),
                displayName: displayName,
                normalizedName: normalizeName(displayName),
                photoUrl: photoUrl,
              });
              authorsUpdated++;
            }

            transaction.set(trackingRef, {
              action: "created",
              timestamp: admin.firestore.FieldValue.serverTimestamp(),
              source: "migration",
            });
          });
        } catch (err) {
          console.error(
              `[ERROR] Failed to process post ${postId} ` +
              `for user ${userId}:`,
              err.message,
          );
          errors++;
        }
      }

      lastDoc = snapshot.docs[snapshot.docs.length - 1];
      if (snapshot.docs.length < batchSize) {
        hasMore = false;
      }
    }
  } catch (globalErr) {
    console.error("[CRITICAL] Migration interrupted:", globalErr.message);
  }

  console.log("\n--- Migration Results ---");
  console.log(`Posts Processed:   ${totalPostsProcessed}`);
  if (!isDryRun) {
    console.log(
        `Posts Tracked:     ${postsAlreadyTracked} ` +
        "(already tracked by triggers)",
    );
    console.log(`Authors Created:   ${authorsCreated}`);
    console.log(`Authors Updated:   ${authorsUpdated}`);
  }
  console.log(`Errors:            ${errors}`);
  console.log("--------------------------\n");

  if (isDryRun) {
    console.log("Dry run complete. No data was modified.");
  } else if (errors === 0) {
    console.log("Migration completed successfully.");
  } else {
    console.log("Migration completed with some errors. Check logs.");
  }
}

backfill().catch((err) => {
  console.error("[FATAL] Script failed:", err);
  process.exit(1);
});
