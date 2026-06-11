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
const String domain = "http://10.99.80.119:5000";
// const String domain = "http://10.99.80.215:8000";

Future<dynamic> httpPostRequest({
  required String route,
  required Map<String, dynamic> body,
  int successCode = 200,
}) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("token");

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
    } else if (response.statusCode == 401) {
      developer.log("JWT token invalid ${response.body}");
      await prefs.remove("token");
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
