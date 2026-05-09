import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  FirebaseAnalytics? _analyticsInstance;

  // Lazy getter to prevent [core/no-app] error if accessed before Firebase.initializeApp()
  FirebaseAnalytics get _analytics {
    _analyticsInstance ??= FirebaseAnalytics.instance;
    return _analyticsInstance!;
  }

  FirebaseAnalyticsObserver getAnalyticsObserver() =>
      FirebaseAnalyticsObserver(analytics: _analytics);

  // App Open Event
  Future<void> logAppOpen() async {
    try {
      await _analytics.logAppOpen();
    } catch (e) {
      print("Analytics Error: $e");
    }
  }

  // Screen View Event
  Future<void> logScreenView(String screenName) async {
    try {
      await _analytics.logScreenView(screenName: screenName);
    } catch (e) {
      print("Analytics Error: $e");
    }
  }

  // AI Question Sent
  Future<void> logAIQuestionSent(String category) async {
    await logEvent(
      'ai_question_sent',
      parameters: {
        'category': category,
      },
    );
  }

  // Week View Opened
  Future<void> logWeekViewOpened(int week) async {
    await logEvent(
      'week_view_opened',
      parameters: {
        'week_number': week,
      },
    );
  }

  // Baby Image Viewed
  Future<void> logBabyImageViewed(int week) async {
    await logEvent(
      'baby_image_viewed',
      parameters: {
        'week_number': week,
      },
    );
  }

  // Forum Post Created
  Future<void> logForumPostCreated(String topic) async {
    await logEvent(
      'forum_post_created',
      parameters: {
        'topic': topic,
      },
    );
  }

  // Forum Comment Added
  Future<void> logForumCommentAdded(String postId) async {
    await logEvent(
      'forum_comment_added',
      parameters: {
        'post_id': postId,
      },
    );
  }

  // Reminder Created
  Future<void> logReminderCreated(String type) async {
    await logEvent(
      'reminder_created',
      parameters: {
        'reminder_type': type,
      },
    );
  }

  // Reusable Log Event Method
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    try {
      await _analytics.logEvent(
        name: name,
        parameters: parameters,
      );
    } catch (e) {
      print("Analytics Error ($name): $e");
    }
  }

  // Maintaining compatibility for any existing logCustomEvent calls
  Future<void> logCustomEvent(String name, Map<String, Object>? parameters) async {
    await logEvent(name, parameters: parameters);
  }
}
