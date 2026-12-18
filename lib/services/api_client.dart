import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException(this.statusCode, this.message);

  @override
  String toString() => 'HTTP $statusCode: $message';
}

class ApiClient {
  static const String _deviceIdKey = 'makam.deviceId';
  static const String _overrideUrl =
      String.fromEnvironment('MAKAM_API_URL', defaultValue: '');

  final http.Client _http;
  final String baseUrl;
  String? _cachedDeviceId;

  ApiClient({http.Client? httpClient, String? baseUrl})
      : _http = httpClient ?? http.Client(),
        baseUrl = baseUrl ?? _defaultBaseUrl();

  static String _defaultBaseUrl() {
    if (_overrideUrl.isNotEmpty) return _overrideUrl;
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:8080/api';
    }
    return 'http://localhost:8080/api';
  }

  Future<String> getDeviceId() async {
    if (_cachedDeviceId != null) return _cachedDeviceId!;
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_deviceIdKey);
    if (id == null || id.isEmpty) {
      id = const Uuid().v4();
      await prefs.setString(_deviceIdKey, id);
    }
    _cachedDeviceId = id;
    return id;
  }

  Future<Map<String, String>> _headers() async {
    final deviceId = await getDeviceId();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'x-user-id': '$deviceId@wordiam.com',
    };
  }

  Future<dynamic> get(String path) async {
    final res = await _http
        .get(Uri.parse('$baseUrl$path'), headers: await _headers())
        .timeout(const Duration(seconds: 20));
    return _handleResponse(res);
  }

  Future<dynamic> post(String path, {Object? body}) async {
    final res = await _http
        .post(
          Uri.parse('$baseUrl$path'),
          headers: await _headers(),
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(const Duration(seconds: 20));
    return _handleResponse(res);
  }

  Future<dynamic> put(String path, {Object? body}) async {
    final res = await _http
        .put(
          Uri.parse('$baseUrl$path'),
          headers: await _headers(),
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(const Duration(seconds: 20));
    return _handleResponse(res);
  }

  Future<dynamic> patch(String path, {Object? body}) async {
    final res = await _http
        .patch(
          Uri.parse('$baseUrl$path'),
          headers: await _headers(),
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(const Duration(seconds: 20));
    return _handleResponse(res);
  }

  Future<void> delete(String path) async {
    final res = await _http
        .delete(Uri.parse('$baseUrl$path'), headers: await _headers())
        .timeout(const Duration(seconds: 20));
    _handleResponse(res);
  }

  dynamic _handleResponse(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(res.statusCode, res.body);
    }
    if (res.body.isEmpty) return null;
    return jsonDecode(utf8.decode(res.bodyBytes));
  }
}
