import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:admin/pages/auth/login/page.dart';
import 'package:admin/utils/authToken.dart';
import 'package:admin/utils/requests.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import 'package:shared_preferences/shared_preferences.dart';

const String ambigoAdminApiKey = apiKey;
const String ambigoAdminBaseUrl = domain;
const String ambigoAdminCentrifugeUrl =
    'wss://go-backend-viu3.onrender.com/connection/websocket?api_key=$apiKey';

class ApiClientException implements Exception {
  ApiClientException(this.statusCode, this.detail);
  final int statusCode;
  final String detail;

  @override
  String toString() => detail;
}

/// Shared Dio client for Ambigo Admin & Hospital Partner calling/realtime APIs,
/// reusing the app's single-flight [refreshAccessToken] logic and SharedPreferences keys.
class ApiClient {
  ApiClient._() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ambigoAdminBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: const {
          'Content-Type': 'application/json; charset=UTF-8',
          'X-API-Key': ambigoAdminApiKey,
        },
        validateStatus: (_) => true,
      ),
    );
  }

  static final ApiClient instance = ApiClient._();

  late final Dio _dio;

  Future<String?> ensureValidAccessToken({bool forceRefresh = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    if (token == null || token.isEmpty) return null;

    if (!forceRefresh && !_isExpiringSoon(token)) {
      return token;
    }
    final res = await refreshAccessToken();
    return res.token;
  }

  static Map<String, dynamic>? decodeJwtPayload(String? token) {
    if (token == null || token.isEmpty) return null;
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      var body = parts[1].replaceAll('-', '+').replaceAll('_', '/');
      switch (body.length % 4) {
        case 2:
          body += '==';
          break;
        case 3:
          body += '=';
          break;
      }
      final decoded = jsonDecode(utf8.decode(base64.decode(body)));
      return decoded is Map<String, dynamic>
          ? decoded
          : (decoded is Map ? Map<String, dynamic>.from(decoded) : null);
    } catch (_) {
      return null;
    }
  }

  static bool _isExpiringSoon(String token) {
    final payload = decodeJwtPayload(token);
    if (payload == null) return true;
    final exp = payload['exp'];
    if (exp is! num) return true;
    final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return exp.toInt() <= nowSec + 60;
  }

  Future<dynamic> get({
    required String route,
    Map<String, dynamic>? queryParameters,
    int successCode = 200,
  }) =>
      _execute(
        (headers) => _dio.get<dynamic>(
          route,
          queryParameters: queryParameters,
          options: Options(headers: headers),
        ),
        successCode: successCode,
      );

  Future<dynamic> post({
    required String route,
    required Map<String, dynamic> body,
    int successCode = 200,
  }) =>
      _execute(
        (headers) => _dio.post<dynamic>(
          route,
          data: body,
          options: Options(headers: headers),
        ),
        successCode: successCode,
      );

  Future<dynamic> _execute(
    Future<Response<dynamic>> Function(Map<String, String> headers) send, {
    int successCode = 200,
    int retryCount = 0,
  }) async {
    try {
      final token = await ensureValidAccessToken();
      final headers = <String, String>{
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };
      final res = await send(headers);
      final raw = res.data;
      final decoded = raw is String && raw.isNotEmpty
          ? _decodeJsonSafe(raw)
          : (raw ?? <String, dynamic>{});

      if (res.statusCode == successCode) {
        return decoded;
      }

      if (res.statusCode == 401 && retryCount == 0) {
        final refreshRes = await refreshAccessToken();
        if (refreshRes.token != null && refreshRes.token!.isNotEmpty) {
          return _execute(send, successCode: successCode, retryCount: 1);
        }
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('access_token');
        await prefs.remove('refresh_token');
        await prefs.remove('session_id');
        resetAuthTokenCache();
        Get.deleteAll(force: true);
        Get.offAll(() => LoginScreen());
        throw ApiClientException(401, 'Session expired. Please log in again.');
      }

      final detail = decoded is Map && decoded['detail'] != null
          ? decoded['detail'].toString()
          : res.data?.toString() ?? 'Request failed';
      throw ApiClientException(res.statusCode ?? 500, detail);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.error is SocketException) {
        throw ApiClientException(503, 'Network timeout or unavailable');
      }
      final status = e.response?.statusCode ?? 500;
      throw ApiClientException(status, e.message ?? 'Request error');
    }
  }

  dynamic _decodeJsonSafe(String text) {
    try {
      return jsonDecode(text);
    } catch (_) {
      return text;
    }
  }
}
