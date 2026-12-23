import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:muslim/src/core/functions/print.dart';
import 'package:muslim/src/features/update/data/models/update_info_model.dart';

class UpdateRepo {
  // Cloudflare Worker dashboard backend (muslim-pro-dashboard repo) on the
  // smart.sd custom domain. The old Vercel deployment
  // (muslimpro-landing.vercel.app) is gone.
  // Public so other services (e.g. FcmDeviceService) share the same origin.
  static const String baseUrl = 'https://muslim-api.smart.sd';
  static const String _apiUrl = '$baseUrl/api/update';
  static const String _logUrl = '$baseUrl/api/log';

  Future<UpdateInfo?> fetchUpdateInfo() async {
    // Web builds update by redeploying; the store-update API also
    // sends no CORS headers, so skip the check entirely on web.
    if (kIsWeb) return null;
    try {
      final response = await http.get(Uri.parse(_apiUrl)).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body) as Map<String, dynamic>;
        final updateInfo = UpdateInfo.fromJson(data);
        
        logUpdateAction('check');
        return updateInfo;
      }
    } catch (e) {
      hisnPrint('Error fetching update info: $e');
    }

    return null;
  }

  Future<void> logUpdateAction(String action) async {
    if (kIsWeb) return;
    try {
      await http.post(
        Uri.parse(_logUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'action': action}),
      ).timeout(const Duration(seconds: 3));
    } catch (e) {
      // Fail silently if offline, logging is secondary
      hisnPrint('Silent error logging action: $e');
    }
  }
}
