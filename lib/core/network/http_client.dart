import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException, File;
import 'dart:math' as math;
import 'package:erp_system/constitem/const_url.dart';
import 'package:erp_system/core/network/header.dart';
import 'package:erp_system/core/storage/token_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;


// ── Exceptions ────────────────────────────────────────────────────────────────

abstract class HttpClientException implements Exception {
  const HttpClientException(this.message);
  final String message;
}

class ApiException extends HttpClientException {
  const ApiException({
    required this.statusCode,
    required String message,
    this.errorCode,
    this.body,
  }) : super(message);
  final int statusCode;
  final String? errorCode;
  final String? body;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isServerError => statusCode >= 500;

  @override
  String toString() => 'ApiException($statusCode, "$message")';
}

class NetworkException extends HttpClientException {
  const NetworkException(String message, {this.cause}) : super(message);
  final Object? cause;
}

class RequestTimeoutException extends HttpClientException {
  const RequestTimeoutException(String message) : super(message);
}

// ── ApiResult ─────────────────────────────────────────────────────────────────

abstract class ApiResult<T> {
  const ApiResult();
}

class ApiSuccess<T> extends ApiResult<T> {
  const ApiSuccess(this.value);
  final T value;
}

class ApiFailure<T> extends ApiResult<T> {
  const ApiFailure(this.exception);
  final HttpClientException exception;
}

// ── HttpClient ────────────────────────────────────────────────────────────────

class HttpClient {
  HttpClient({
    http.Client? client,
    this.timeout = const Duration(seconds: 30),
    this.maxRetries = 2,
    this.retryDelay = const Duration(milliseconds: 500),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;
  final int maxRetries;
  final Duration retryDelay;

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final q = query?.map((k, v) => MapEntry(k, '$v'));
    return Uri.parse('${ConstUrl.baseUrl}$path').replace(queryParameters: q);
  }

  Map<String, dynamic> _decodeOrThrow(http.Response resp) {
    final text = resp.body.isEmpty ? '{}' : resp.body;
    dynamic decoded;
    try {
      decoded = jsonDecode(text);
    } catch (_) {
      decoded = <String, dynamic>{};
    }
    final payload = decoded is Map<String, dynamic>
        ? decoded
        : <String, dynamic>{'data': decoded};
    if (resp.statusCode >= 200 && resp.statusCode < 300) return payload;
    throw ApiException(
      statusCode: resp.statusCode,
      message: payload['message'] is String
          ? payload['message'] as String
          : 'Request failed',
      errorCode: payload['code'] is String ? payload['code'] as String : null,
      body: kDebugMode ? text : null,
    );
  }

  Future<http.Response> _send(
    Future<http.Response> Function() fn, {
    required String label,
  }) async {
    for (var attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        return await fn().timeout(timeout);
      } on TimeoutException {
        if (attempt == maxRetries)
          throw RequestTimeoutException('Request "$label" timed out.');
      } on SocketException catch (e) {
        if (attempt == maxRetries)
          throw NetworkException('No network connection.', cause: e);
      } on http.ClientException catch (e) {
        if (attempt == maxRetries)
          throw NetworkException('HTTP error: ${e.message}', cause: e);
      }
      final jitter = (math.Random().nextDouble() * 0.5 + 0.75);
      await Future.delayed(retryDelay * math.pow(2, attempt).toInt() * jitter);
    }
    throw StateError('Unreachable');
  }

  Future<Map<String, String>> _buildHeaders(
    bool auth, {
    bool isJson = true,
  }) async {
    final token = auth ? await TokenHelper.instance.read() : null;
    return Headers.buildHeaders(token, isJson: isJson);
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? query,
    bool auth = false,
  }) async {
    final resp = await _send(
      () async =>
          _client.get(_uri(path, query), headers: await _buildHeaders(auth)),
      label: 'GET $path',
    );
    return _decodeOrThrow(resp);
  }

  Future<List<dynamic>> getJsonList(
    String path, {
    Map<String, dynamic>? query,
    bool auth = false,
  }) async {
    final m = await getJson(path, query: query, auth: auth);
    final d = m['data'];
    if (d is List) return d;
    throw const ApiException(
      statusCode: 200,
      message: 'Expected JSON array under "data".',
    );
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) async {
    final resp = await _send(
      () async => _client.post(
        _uri(path),
        headers: await _buildHeaders(auth),
        body: jsonEncode(body ?? {}),
      ),
      label: 'POST $path',
    );
    return _decodeOrThrow(resp);
  }

  Future<Map<String, dynamic>> putJson(
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) async {
    final resp = await _send(
      () async => _client.put(
        _uri(path),
        headers: await _buildHeaders(auth),
        body: jsonEncode(body ?? {}),
      ),
      label: 'PUT $path',
    );
    return _decodeOrThrow(resp);
  }

  Future<Map<String, dynamic>> patchJson(
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) async {
    final resp = await _send(
      () async => _client.patch(
        _uri(path),
        headers: await _buildHeaders(auth),
        body: jsonEncode(body ?? {}),
      ),
      label: 'PATCH $path',
    );
    return _decodeOrThrow(resp);
  }

  Future<Map<String, dynamic>> deleteJson(
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) async {
    final resp = await _send(() async {
      final req = http.Request('DELETE', _uri(path))
        ..headers.addAll(await _buildHeaders(auth))
        ..body = jsonEncode(body ?? {});
      return http.Response.fromStream(await _client.send(req));
    }, label: 'DELETE $path');
    return _decodeOrThrow(resp);
  }

  /// Multipart POST — for file + field uploads.
  ///
  /// [fields] are string key/value pairs.
  /// [files] maps field names to [File]? — null entries are silently skipped.
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required Map<String, String> fields,
    Map<String, File?> files = const {},
    bool auth = false,
  }) async {
    final headers = await _buildHeaders(auth, isJson: false);
    final resp = await _send(() async {
      final req = http.MultipartRequest('POST', _uri(path))
        ..headers.addAll(headers)
        ..fields.addAll(fields);
      for (final entry in files.entries) {
        if (entry.value == null) continue;
        req.files.add(
          await http.MultipartFile.fromPath(entry.key, entry.value!.path),
        );
      }
      return http.Response.fromStream(await _client.send(req));
    }, label: 'POST(multipart) $path');
    return _decodeOrThrow(resp);
  }

  // ── Safe (non-throwing) variants ─────────────────────────────────────────

  Future<ApiResult<Map<String, dynamic>>> safeGetJson(
    String path, {
    Map<String, dynamic>? query,
    bool auth = false,
  }) async {
    try {
      return ApiSuccess(await getJson(path, query: query, auth: auth));
    } on HttpClientException catch (e) {
      return ApiFailure(e);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> safePostJson(
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) async {
    try {
      return ApiSuccess(await postJson(path, body: body, auth: auth));
    } on HttpClientException catch (e) {
      return ApiFailure(e);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> safePutJson(
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) async {
    try {
      return ApiSuccess(await putJson(path, body: body, auth: auth));
    } on HttpClientException catch (e) {
      return ApiFailure(e);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> safePatchJson(
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) async {
    try {
      return ApiSuccess(await patchJson(path, body: body, auth: auth));
    } on HttpClientException catch (e) {
      return ApiFailure(e);
    }
  }

  Future<ApiResult<Map<String, dynamic>>> safeDeleteJson(
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) async {
    try {
      return ApiSuccess(await deleteJson(path, body: body, auth: auth));
    } on HttpClientException catch (e) {
      return ApiFailure(e);
    }
  }

  void close() => _client.close();
}
