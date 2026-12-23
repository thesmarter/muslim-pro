import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/core/functions/print.dart';
import 'package:muslim/src/features/update/data/repository/update_repo.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Registers this device's FCM token with the Cloudflare dashboard worker so
/// the device can be targeted by build / platform / country from the
/// notifications dashboard.
///
/// The worker tag-assigns the token to the Firebase project that minted it:
/// it matches `project_id` (this app's `FirebaseApp.options.projectId`)
/// against its two service accounts — `almuslim-pro` (new, builds >= 45)
/// vs `mymus-pro` (old, builds < 45) — and falls back to the build number.
///
/// Note: installs older than this code never register a token and stay
/// reachable only via FCM topics (`all`/`info`/`dev`), which the worker
/// broadcasts to both projects. Failures are silent on purpose: token
/// registration must never break app startup, and the next launch or token
/// refresh retries it.
class FcmDeviceService {
  const FcmDeviceService();

  /// Ask permission, register the current token, and keep re-registering
  /// whenever FCM rotates it.
  Future<void> registerCurrentToken() async {
    if (kIsWeb) return;
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      // getToken/onTokenRefresh are deprecated in firebase_messaging 17 in
      // favor of register()/onRegistered, but kept here deliberately: they
      // work across all supported platforms today, while a migration needs
      // on-device verification. Revisit when the FCM layer is next touched.
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        unawaited(_registerToken(token));
      }
      // ignore: deprecated_member_use
      messaging.onTokenRefresh.listen((newToken) {
        unawaited(_registerToken(newToken));
      });
    } catch (e) {
      hisnPrint('FCM device registration failed: $e');
    }
  }

  Future<void> _registerToken(String token) async {
    try {
      final packageInfo = sl<PackageInfo>();
      final platform = switch (defaultTargetPlatform) {
        TargetPlatform.iOS => 'ios',
        TargetPlatform.android => 'android',
        _ => 'android',
      };
      await http
          .post(
            Uri.parse('${UpdateRepo.baseUrl}/api/devices/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'token': token,
              'platform': platform,
              'build': int.tryParse(packageInfo.buildNumber),
              'version': packageInfo.version,
              'project_id': Firebase.app().options.projectId,
              'locale': PlatformDispatcher.instance.locale.languageCode,
            }),
          )
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      // Offline / worker down: token refresh and next launch retry.
      hisnPrint('FCM token register failed: $e');
    }
  }
}
