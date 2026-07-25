import 'package:flutter/material.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';

class ReviewService {
  static final ReviewService _instance = ReviewService._internal();
  factory ReviewService() => _instance;
  ReviewService._internal();

  final InAppReview _inAppReview = InAppReview.instance;

  static const String _keyLaunchCount = 'review_launch_count';
  static const String _keyLastRequestDate = 'review_last_request_date';
  static const String _keyFirstLaunchDate = 'review_first_launch_date';

  /// Increments launch count and checks if review should be requested
  Future<void> checkReview(BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // 1. Increment launch count
      int launchCount = prefs.getInt(_keyLaunchCount) ?? 0;
      launchCount++;
      await prefs.setInt(_keyLaunchCount, launchCount);

      // 2. Set first launch date if not exists
      String? firstLaunchStr = prefs.getString(_keyFirstLaunchDate);
      if (firstLaunchStr == null) {
        firstLaunchStr = DateTime.now().toIso8601String();
        await prefs.setString(_keyFirstLaunchDate, firstLaunchStr);
      }

      // 3. Get last request date
      String? lastRequestStr = prefs.getString(_keyLastRequestDate);

      // 4. Logic verification
      final firstLaunchDate = DateTime.parse(firstLaunchStr);
      final daysSinceFirstLaunch = DateTime.now().difference(firstLaunchDate).inDays;
      
      bool shouldShow = false;

      if (lastRequestStr == null) {
        // First time requesting: Need 5 launches AND at least 3 days of usage
        if (launchCount >= 5 && daysSinceFirstLaunch >= 3) {
          shouldShow = true;
        }
      } else {
        // Subsequent requests: At least 30 days since last request
        final lastRequestDate = DateTime.parse(lastRequestStr);
        final daysSinceLastRequest = DateTime.now().difference(lastRequestDate).inDays;
        if (daysSinceLastRequest >= 30) {
          shouldShow = true;
        }
      }

      if (shouldShow) {
        if (await _inAppReview.isAvailable()) {
          if (context.mounted) {
            _showReviewDialog(context);
          }
        }
      }
    } catch (e) {
      debugPrint('App Review Service Error: $e');
    }
  }

  void _showReviewDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.star_rounded,
                  size: 48,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Na ndihmoni të përmirësohemi ❤️',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Nëse po ju ndihmon Shtatzania Ime në këtë udhëtim, do të na gëzonte shumë një vlerësim nga ju.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Column(
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(context);
                      await _recordRequest();
                      // This triggers the native in-app review dialog
                      try {
                        await _inAppReview.requestReview();
                      } catch (e) {
                        debugPrint('In-app review request failed: $e');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      elevation: 0,
                    ),
                    child: const Text(
                      'VLERËSO APLIKACIONIN',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () async {
                      Navigator.pop(context);
                      await _recordRequest(); // Record to respect the 30-day delay
                    },
                    child: Text(
                      'NDOSHTA MË VONË',
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _recordRequest() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastRequestDate, DateTime.now().toIso8601String());
  }
}
