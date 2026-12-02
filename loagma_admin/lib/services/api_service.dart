import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

class ApiException implements Exception {
  final int? statusCode;
  final String message;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiService {
  final String baseUrl;
  final http.Client _client;

  ApiService({
    String? baseUrl,
    http.Client? client,
  })  : baseUrl = (baseUrl ?? AppConfig.apiBaseUrl).replaceAll(RegExp(r'/$'), ''),
        _client = client ?? http.Client();

  Uri _buildUri(String path, [Map<String, String>? queryParams]) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$baseUrl$normalizedPath');
    if (queryParams == null || queryParams.isEmpty) {
      return uri;
    }
    final cleaned = <String, String>{};
    queryParams.forEach((key, value) {
      if (value.trim().isNotEmpty) {
        cleaned[key] = value.trim();
      }
    });
    return uri.replace(queryParameters: cleaned.isEmpty ? null : cleaned);
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParams,
  }) async {
    return _send(
      () => _client
          .get(_buildUri(path, queryParams), headers: _jsonHeaders())
          .timeout(AppConfig.requestTimeout),
    );
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    return _send(
      () => _client
          .post(
            _buildUri(path),
            headers: _jsonHeaders(),
            body: jsonEncode(body ?? const {}),
          )
          .timeout(AppConfig.requestTimeout),
    );
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    return _send(
      () => _client
          .put(
            _buildUri(path),
            headers: _jsonHeaders(),
            body: jsonEncode(body ?? const {}),
          )
          .timeout(AppConfig.requestTimeout),
    );
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    return _send(
      () => _client
          .patch(
            _buildUri(path),
            headers: _jsonHeaders(),
            body: jsonEncode(body ?? const {}),
          )
          .timeout(AppConfig.requestTimeout),
    );
  }

  Future<Map<String, dynamic>> delete(String path) async {
    return _send(
      () => _client
          .delete(_buildUri(path), headers: _jsonHeaders())
          .timeout(AppConfig.requestTimeout),
    );
  }

  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required Map<String, String> fields,
    required String fileField,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    try {
      final request = http.MultipartRequest('POST', _buildUri(path));
      request.fields.addAll(fields);
      request.files.add(
        http.MultipartFile.fromBytes(
          fileField,
          fileBytes,
          filename: fileName,
        ),
      );
      final streamedResponse =
          await request.send().timeout(AppConfig.requestTimeout);
      final response = await http.Response.fromStream(streamedResponse);
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiException(
        'Request timed out. Please ensure the backend server is running.',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Network error: Unable to reach backend ($e)');
    }
  }

  String resumePreviewUrl(String applicationId) {
    return '$baseUrl/applications/$applicationId/resume';
  }

  String resumeDownloadUrl(String applicationId) {
    return '$baseUrl/applications/$applicationId/resume?download=true';
  }

  Map<String, String> _jsonHeaders() => const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() requestFn,
  ) async {
    try {
      final response = await requestFn();
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiException(
        'Request timed out. Please check if the backend server is running.',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        'Cannot connect to backend API at $baseUrl. Please ensure the server is running.',
      );
    }
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    Map<String, dynamic> decoded = {};
    if (response.body.isNotEmpty) {
      try {
        final raw = jsonDecode(response.body);
        if (raw is Map<String, dynamic>) {
          decoded = raw;
        }
      } catch (_) {
        throw ApiException(
          'Unexpected response from server (${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final message = (decoded['message'] ??
            'Request failed with status code ${response.statusCode}')
        .toString();
    throw ApiException(message, statusCode: response.statusCode);
  }
}
