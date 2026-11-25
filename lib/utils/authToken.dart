import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String refreshDomain = "https://ambigo-server-559193701066.asia-south1.run.app";
const String refreshApiKey = "fnw4ua8bdueu5vckkhg56jaq8xy9m8";

class RefreshResult {
  RefreshResult(this.token, this.reason);

  final String? token;
  final String? reason;
}

Future<RefreshResult>? _refreshInFlight;
DateTime? _lastRefreshAttempt;
DateTime? _lastSuccessTime;
String? _cachedAccessToken;

/// Clears cached token when user explicitly logs out or clears session.
void resetAuthTokenCache() {
  _cachedAccessToken = null;
  _lastSuccessTime = null;
  _lastRefreshAttempt = null;
}

/// Refreshes the access token with a single-flight guard: concurrent callers
/// (such as multiple dashboard widgets mounting simultaneously) share the
/// same in-flight HTTP request.
Future<RefreshResult> refreshAccessToken() {
  _refreshInFlight ??= _doRefresh().whenComplete(() => _refreshInFlight = null);
  return _refreshInFlight!;
}

Future<RefreshResult> _doRefresh() async {
  final now = DateTime.now();

  // If a token was successfully refreshed within the last 30 seconds, reuse it.
  // The server-minted JWT has a 15-minute TTL, so a 30s window is completely safe
  // and prevents runaway refresh loops.
  if (_cachedAccessToken != null &&
      _lastSuccessTime != null &&
      now.difference(_lastSuccessTime!).inSeconds < 30) {
    return RefreshResult(_cachedAccessToken, null);
  }

  // Cooldown on rapid repeated attempts: prevent hammering on network or server errors.
  if (_lastRefreshAttempt != null &&
      now.difference(_lastRefreshAttempt!).inSeconds < 5) {
    return RefreshResult(null, "throttled");
  }
  _lastRefreshAttempt = now;

  try {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString("refresh_token");
    if (refreshToken == null) return RefreshResult(null, null);

    // Keep the session's push token fresh (FCM tokens rotate independently).
    String? fcmToken;
    try {
      fcmToken = await FirebaseMessaging.instance.getToken();
    } catch (_) {}

    final resp = await http
        .post(
          Uri.parse("$refreshDomain/api/v2/auth/refresh"),
          headers: {'Content-Type': 'application/json; charset=UTF-8', 'X-API-Key': refreshApiKey},
          body: jsonEncode({"refresh_token": refreshToken, "fcm_token": fcmToken}),
        )
        .timeout(const Duration(seconds: 20));

    if (resp.statusCode == 200) {
      final data = jsonDecode(utf8.decode(resp.bodyBytes));
      final newAccessToken = data["access_token"] as String?;
      final newRefreshToken = data["refresh_token"] as String?;
      if (newAccessToken != null) {
        _lastSuccessTime = DateTime.now();
        _cachedAccessToken = newAccessToken;
        await prefs.setString("access_token", newAccessToken);
      }
      if (newRefreshToken != null) {
        await prefs.setString("refresh_token", newRefreshToken);
      }
      final sessionId = data["session_id"];
      if (sessionId is String) {
        await prefs.setString("session_id", sessionId);
      }
      return RefreshResult(newAccessToken, null);
    }
    if (resp.statusCode == 401) {
      _cachedAccessToken = null;
      _lastSuccessTime = null;
      final decoded = _decodeResponse(utf8.decode(resp.bodyBytes));
      final reason = (decoded is Map && decoded["reason"] != null)
          ? decoded["reason"].toString()
          : "unauthorized";
      return RefreshResult(null, reason);
    }
  } catch (_) {}
  return RefreshResult(null, null);
}

dynamic _decodeResponse(String responseText) {
  try {
    return jsonDecode(responseText);
  } catch (_) {
    return {"detail": responseText.trim().isEmpty ? "Server error, try again" : responseText.trim()};
  }
}
