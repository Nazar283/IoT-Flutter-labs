import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:my_project/core/config/app_env.dart';

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<Map<String, dynamic>> getJson(String path, {String? token}) async {
    final response = await _client
        .get(_uri(path), headers: _headers(token))
        .timeout(const Duration(seconds: 8));
    return _decodeMap(response);
  }

  Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    final response = await _client
        .post(_uri(path), headers: _headers(token), body: jsonEncode(body))
        .timeout(const Duration(seconds: 8));
    return _decodeMap(response);
  }

  Future<Map<String, dynamic>> putJson(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    final response = await _client
        .put(_uri(path), headers: _headers(token), body: jsonEncode(body))
        .timeout(const Duration(seconds: 8));
    return _decodeMap(response);
  }

  Future<void> delete(String path, {String? token}) async {
    final response = await _client
        .delete(_uri(path), headers: _headers(token))
        .timeout(const Duration(seconds: 8));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('API delete failed: ${response.statusCode}');
    }
  }

  Uri _uri(String path) => Uri.parse('${AppEnv.apiBaseUrl}$path');

  Map<String, String> _headers(String? token) {
    final headers = <String, String>{'Content-Type': 'application/json'};
    final runtimeToken = token?.trim() ?? '';
    if (runtimeToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $runtimeToken';
    } else if (AppEnv.apiToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer ${AppEnv.apiToken}';
    }
    return headers;
  }

  Map<String, dynamic> _decodeMap(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('API request failed: ${response.statusCode}');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) return decoded;
    throw Exception('Unexpected API response');
  }
}
