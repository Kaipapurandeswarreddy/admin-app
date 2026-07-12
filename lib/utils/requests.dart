import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:admin/pages/auth/login/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String apiKey = "fnw4ua8bdueu5vckkhg56jaq8xy9m8";
// const String domain = "http://10.99.80.119:5000";
// const String domain = "http://10.99.80.119:5000";
// const String domain = "http://10.99.80.119:5000";
const String domain = "https://go-backend-viu3.onrender.com";
// const String domain = "http://10.223.167.119:8080";
// const String domain = "http://10.99.80.215:8000";

Future<dynamic> httpPostRequest({
  required String route,
  required Map<String, dynamic> body,
  int successCode = 200,
  int retryCount = 0,
}) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("access_token");

    final response = await http.post(
      Uri.parse(domain + route),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'X-API-Key': apiKey,
        'Authorization': token != null ? 'Bearer $token' : '',
      },
      body: jsonEncode(body),
    );

    final decodedResponse = jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode == successCode) {
      return decodedResponse;
    } else if (response.statusCode == 401 && retryCount == 0) {
      // Try refresh token before logging out
      final refreshToken = prefs.getString("refresh_token");
      if (refreshToken != null) {
        try {
          final refreshResponse = await http.post(
            Uri.parse("$domain/api/v2/auth/refresh"),
            headers: <String, String>{'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode({"refresh_token": refreshToken}),
          );
          if (refreshResponse.statusCode == 200) {
            final refreshData = jsonDecode(utf8.decode(refreshResponse.bodyBytes));
            await prefs.setString("access_token", refreshData["access_token"]);
            await prefs.setString("refresh_token", refreshData["refresh_token"]);
            return httpPostRequest(route: route, body: body, successCode: successCode, retryCount: 1);
          }
        } catch (_) {}
      }
      developer.log("JWT token invalid ${response.body}");
      await prefs.remove("access_token");
      await prefs.remove("refresh_token");
      Get.offAll(() => LoginScreen());
      throw HTTPException(decodedResponse["detail"] ?? "Auth expired, please login");
    } else if (response.statusCode == 401) {
      developer.log("JWT token invalid ${response.body}");
      await prefs.remove("access_token");
      await prefs.remove("refresh_token");
      Get.offAll(() => LoginScreen());
      throw HTTPException(decodedResponse["detail"] ?? "Auth expired, please login");
    } else {
      throw HTTPException(decodedResponse["detail"] ?? "Server error, try again");
    }
  // ignore: unused_catch_clause
  } on HTTPException catch (e) {
    rethrow;
  } on SocketException {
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
