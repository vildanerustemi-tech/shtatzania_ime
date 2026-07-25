import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';

class UpdateService {
  static final UpdateService _instance = UpdateService._internal();
  factory UpdateService() => _instance;
  UpdateService._internal();

  final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;

  Future<void> init() async {
    try {
      await _remoteConfig.setDefaults({
        'minimum_version_android': '1.0.0',
        'latest_version_android': '1.0.0',
        'android_store_url': 'https://play.google.com/store/apps/details?id=com.shtatzania.shtatzania_ime_new',
        'minimum_version_ios': '1.0.0',
        'latest_version_ios': '1.0.0',
        'ios_store_url': 'https://apps.apple.com/app/id6739504620',
      });

      await _remoteConfig.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: const Duration(hours: 1),
      ));
    } catch (e) {
      debugPrint('Remote Config Init Error: $e');
    }
  }

  Future<bool> checkForUpdates(BuildContext context) async {
    try {
      // 1. Fetch with timeout to prevent blocking the app
      await _remoteConfig.fetchAndActivate().timeout(const Duration(seconds: 5));

      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      final String minVersion = Platform.isAndroid
          ? _remoteConfig.getString('minimum_version_android')
          : _remoteConfig.getString('minimum_version_ios');

      final String latestVersion = Platform.isAndroid
          ? _remoteConfig.getString('latest_version_android')
          : _remoteConfig.getString('latest_version_ios');

      final String storeUrl = Platform.isAndroid
          ? _remoteConfig.getString('android_store_url')
          : _remoteConfig.getString('ios_store_url');

      // 2. Priority: Force Update
      if (_isVersionLower(currentVersion, minVersion)) {
        if (context.mounted) {
          _showUpdateDialog(context, storeUrl, isForce: true);
        }
        return false; // Stop navigation
      }

      // 3. Optional Update
      if (_isVersionLower(currentVersion, latestVersion)) {
        if (context.mounted) {
          _showUpdateDialog(context, storeUrl, isForce: false);
        }
        return true; // Proceed while dialog is shown
      }
    } catch (e) {
      debugPrint('Update Check Error: $e');
    }
    return true; // Default proceed if error
  }

  bool _isVersionLower(String current, String target) {
    try {
      List<int> currentParts = current.split('.').map((e) => int.tryParse(e) ?? 0).toList();
      List<int> targetParts = target.split('.').map((e) => int.tryParse(e) ?? 0).toList();

      for (var i = 0; i < 3; i++) {
        int c = i < currentParts.length ? currentParts[i] : 0;
        int t = i < targetParts.length ? targetParts[i] : 0;
        if (c < t) return true;
        if (c > t) return false;
      }
    } catch (e) {
      return false;
    }
    return false;
  }

  void _showUpdateDialog(BuildContext context, String url, {required bool isForce}) {
    showDialog(
      context: context,
      barrierDismissible: !isForce,
      builder: (context) => WillPopScope(
        onWillPop: () async => !isForce,
        child: Dialog(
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
                // Professional Icon
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isForce ? Icons.system_update_rounded : Icons.rocket_launch_rounded,
                    size: 48,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 24),
                // Title
                Text(
                  isForce ? 'Përditësim i Detyrueshëm' : 'Na ndihmoni të përmirësohemi ❤️',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                // Description
                Text(
                  isForce
                      ? 'Ju lutem përditësoni aplikacionin për të vazhduar përdorimin e tij me performancë maksimale.'
                      : 'Kemi shtuar funksionalitete të reja dhe kemi përmirësuar përvojën tuaj. Dëshironi ta përditësoni tani?',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                // Action Buttons
                ElevatedButton(
                  onPressed: () => _launchURL(url),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    elevation: 0,
                  ),
                  child: const Text(
                    'PËRDITËSO TANI',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                if (!isForce) ...[
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'MË VONË',
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Could not launch store URL: $e');
    }
  }
}
