import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:math';

import 'package:admin/pages/auth/login/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String apiKey = "fnw4ua8bdueu5vckkhg56jaq8xy9m8";
const String domain = "https://ambigo-server-559193701066.asia-south1.run.app";
const int maxRetries = 3;

String? _jwtPayload(String token) {
  try {
    final parts = token.split(".");
    if (parts.length != 3) return null;
    String body = parts[1].replaceAll('-', '+').replaceAll('_', '/');
    switch (body.length % 4) {
      case 2: body += '=='; break;
      case 3: body += '='; break;
    }
    return utf8.decode(base64.decode(body));
  } catch (_) {
    return null;
  }
}

bool _isTokenExpired(String token) {
  final payload = _jwtPayload(token);
  if (payload == null) return true;
  try {
    final data = jsonDecode(payload);
    final exp = data["exp"];
    return exp is! int || exp <= DateTime.now().millisecondsSinceEpoch ~/ 1000;
  } catch (_) {
    return true;
  }
}

Future<String?> _refreshAccessToken() async {
  final prefs = await SharedPreferences.getInstance();
  final refreshToken = prefs.getString("refresh_token");
  if (refreshToken == null) return null;
  try {
    final resp = await http
        .post(
          Uri.parse("$domain/api/v2/auth/refresh"),
          headers: {'Content-Type': 'application/json; charset=UTF-8', 'X-API-Key': apiKey},
          body: jsonEncode({"refresh_token": refreshToken}),
        )
        .timeout(Duration(seconds: 10));
    if (resp.statusCode == 200) {
      final data = jsonDecode(utf8.decode(resp.bodyBytes));
      await prefs.setString("access_token", data["access_token"]);
      await prefs.setString("refresh_token", data["refresh_token"]);
      return data["access_token"];
    }
  } catch (_) {}
  return null;
}

Future<dynamic> httpGetRequest({required String route, int successCode = 200, int retryCount = 0}) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("access_token");

    if (token != null && _isTokenExpired(token)) {
      final newToken = await _refreshAccessToken();
      if (newToken != null) token = newToken;
    }

    final response = await http
        .get(
          Uri.parse(domain + route),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
            'X-API-Key': apiKey,
            'Authorization': token != null ? 'Bearer $token' : '',
          },
        )
        .timeout(Duration(seconds: 15));

    final responseText = utf8.decode(response.bodyBytes);
    final decodedResponse = responseText.isNotEmpty ? jsonDecode(responseText) : {};

    if (response.statusCode == successCode) {
      return decodedResponse;
    }

    if (response.statusCode == 401 && retryCount == 0) {
      final newToken = await _refreshAccessToken();
      if (newToken != null) {
        return httpGetRequest(route: route, successCode: successCode, retryCount: 1);
      }
      developer.log("JWT token invalid ${response.body}");
      await prefs.remove("access_token");
      await prefs.remove("refresh_token");
      Get.offAll(() => LoginScreen());
      throw HTTPException(decodedResponse["detail"] ?? "Auth expired, please login");
    }

    if (response.statusCode == 401) {
      developer.log("JWT token invalid ${response.body}");
      await prefs.remove("access_token");
      await prefs.remove("refresh_token");
      Get.offAll(() => LoginScreen());
      throw HTTPException(decodedResponse["detail"] ?? "Auth expired, please login");
    }

    if (response.statusCode >= 400 && response.statusCode < 500) {
      throw HTTPException(decodedResponse["detail"] ?? "Request failed");
    }

    throw HTTPException(decodedResponse["detail"] ?? "Server error, try again");
  } on TimeoutException {
    if (retryCount < maxRetries) {
      final ceil = ((1 << retryCount) * 1000).clamp(1000, 32000);
      await Future.delayed(Duration(milliseconds: Random().nextInt(ceil) + 1));
      return httpGetRequest(route: route, successCode: successCode, retryCount: retryCount + 1);
    }
    throw HTTPException("Request timed out, please try again.");
  } on HTTPException catch (e) {
    rethrow;
  } on SocketException {
    if (retryCount < maxRetries) {
      final ceil = ((1 << retryCount) * 1000).clamp(1000, 32000);
      await Future.delayed(Duration(milliseconds: Random().nextInt(ceil) + 1));
      return httpGetRequest(route: route, successCode: successCode, retryCount: retryCount + 1);
    }
    throw HTTPException("No internet connection.");
  } catch (e) {
    safePrint(e);
    throw HTTPException("Connection timed out!!");
  }
}

Future<dynamic> httpPostRequest({required String route, required dynamic body, int successCode = 200, int retryCount = 0}) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("access_token");

    // Pre-check token expiry and refresh if needed
    if (token != null && _isTokenExpired(token)) {
      final newToken = await _refreshAccessToken();
      if (newToken != null) token = newToken;
    }

    final response = await http
        .post(
          Uri.parse(domain + route),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
            'X-API-Key': apiKey,
            'Authorization': token != null ? 'Bearer $token' : '',
          },
          body: jsonEncode(body),
        )
        .timeout(Duration(seconds: 15));

    final responseText = utf8.decode(response.bodyBytes);
    final decodedResponse = responseText.isNotEmpty ? jsonDecode(responseText) : {};

    if (response.statusCode == successCode) {
      return decodedResponse;
    }

    // 401 — token rejected by server, try refresh once
    if (response.statusCode == 401 && retryCount == 0) {
      final newToken = await _refreshAccessToken();
      if (newToken != null) {
        return httpPostRequest(route: route, body: body, successCode: successCode, retryCount: 1);
      }
      developer.log("JWT token invalid ${response.body}");
      await prefs.remove("access_token");
      await prefs.remove("refresh_token");
      Get.offAll(() => LoginScreen());
      throw HTTPException(decodedResponse["detail"] ?? "Auth expired, please login");
    }

    // 401 on retry — logout immediately
    if (response.statusCode == 401) {
      developer.log("JWT token invalid ${response.body}");
      await prefs.remove("access_token");
      await prefs.remove("refresh_token");
      Get.offAll(() => LoginScreen());
      throw HTTPException(decodedResponse["detail"] ?? "Auth expired, please login");
    }

    // 4xx client errors (excluding 401) — never retry
    if (response.statusCode >= 400 && response.statusCode < 500) {
      throw HTTPException(decodedResponse["detail"] ?? "Request failed");
    }

    // 5xx — POST is not idempotent, do NOT retry (could duplicate bookings/payments)
    throw HTTPException(decodedResponse["detail"] ?? "Server error, try again");
  } on TimeoutException {
    if (retryCount < maxRetries) {
      final ceil = ((1 << retryCount) * 1000).clamp(1000, 32000);
      await Future.delayed(Duration(milliseconds: Random().nextInt(ceil) + 1));
      return httpPostRequest(route: route, body: body, successCode: successCode, retryCount: retryCount + 1);
    }
    throw HTTPException("Request timed out, please try again.");
  } on HTTPException catch (e) {
    rethrow;
  } on SocketException {
    if (retryCount < maxRetries) {
      final ceil = ((1 << retryCount) * 1000).clamp(1000, 32000);
      await Future.delayed(Duration(milliseconds: Random().nextInt(ceil) + 1));
      return httpPostRequest(route: route, body: body, successCode: successCode, retryCount: retryCount + 1);
    }
    throw HTTPException("No internet connection.");
  } catch (e) {
    safePrint(e);
    throw HTTPException("Connection timed out!!");
  }
}

class HTTPException {
  HTTPException(this.detail);

  final String detail;

  @override
  String toString() {
    return detail;
  }
}
