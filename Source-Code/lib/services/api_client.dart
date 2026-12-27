import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config/api_config.dart';

/// Typed HTTP/network exception surfaced cleanly to ReadyAll UI.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Centralized REST API client with JWT injection, timeout, and error parsing.
class ApiClient {
  ApiClient({
    required String baseUrl,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 25),
    this.maxGetRetries = 1,
  })  : _baseUrl = ApiConfig.normalize(baseUrl),
        _httpClient = httpClient ?? http.Client();

  String _baseUrl;
  String? _authToken;
  final http.Client _httpClient;
  final Duration timeout;
  final int maxGetRetries;

  String get baseUrl => _baseUrl;
  String? get authToken => _authToken;

  void updateBaseUrl(String nextUrl) {
    _baseUrl = ApiConfig.normalize(nextUrl);
  }

  void setAuthToken(String? token) {
    _authToken = (token != null && token.trim().isNotEmpty) ? token.trim() : null;
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParameters,
  }) =>
      _send('GET', path, queryParameters: queryParameters);

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send('POST', path, body: body);

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send('PUT', path, body: body);

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send('PATCH', path, body: body);

  Future<Map<String, dynamic>> delete(String path) => _send('DELETE', path);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) async {
    final Uri raw = Uri.parse('$_baseUrl$path');
    final Uri uri = queryParameters != null && queryParameters.isNotEmpty
        ? raw.replace(queryParameters: queryParameters)
        : raw;

    final Map<String, String> headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (_authToken != null) 'Authorization': 'Bearer $_authToken',
    };

    final int attempts = method == 'GET' ? maxGetRetries + 1 : 1;
    for (int attempt = 0; attempt < attempts; attempt++) {
      try {
        final http.Response response;
        final String? encoded = body != null ? jsonEncode(body) : null;

        switch (method) {
          case 'GET':
            response =
                await _httpClient.get(uri, headers: headers).timeout(timeout);
          case 'POST':
            response = await _httpClient
                .post(uri, headers: headers, body: encoded)
                .timeout(timeout);
          case 'PUT':
            response = await _httpClient
                .put(uri, headers: headers, body: encoded)
                .timeout(timeout);
          case 'PATCH':
            response = await _httpClient
                .patch(uri, headers: headers, body: encoded)
                .timeout(timeout);
          case 'DELETE':
            response = await _httpClient
                .delete(uri, headers: headers)
                .timeout(timeout);
          default:
            throw ApiException('Unsupported HTTP method: $method');
        }

        Map<String, dynamic> data = const <String, dynamic>{};
        if (response.body.isNotEmpty) {
          final dynamic decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic>) {
            data = decoded;
          }
        }

        if (response.statusCode >= 200 && response.statusCode < 300) {
          return data;
        }

        final String message = data['message']?.toString() ??
            'Request failed (${response.statusCode}).';
        throw ApiException(message, statusCode: response.statusCode);
      } on ApiException {
        rethrow;
      } on TimeoutException {
        if (attempt + 1 < attempts) {
          await Future<void>.delayed(const Duration(milliseconds: 350));
          continue;
        }
        throw const ApiException(
          'Server took too long to respond. If using Render free hosting, it may be waking up — please try again in 30 seconds.',
        );
      } on FormatException {
        throw const ApiException(
          'Received an unexpected response from the server.',
        );
      } catch (_) {
        if (attempt + 1 < attempts) {
          await Future<void>.delayed(const Duration(milliseconds: 350));
          continue;
        }
        throw ApiException(
          'No internet connection or cannot reach server at $_baseUrl. Check Wi-Fi/mobile data and try again.',
        );
      }
    }
    throw const ApiException('Request could not be completed.');
  }

  void dispose() {
    _httpClient.close();
  }
}
