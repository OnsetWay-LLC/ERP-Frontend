import 'dart:io' show File;

import 'package:erp_system/core/network/http_client.dart';
import 'package:erp_system/core/network/http_client.dart';

/// Convenience wrapper around [HttpClient] that always sends `auth: true`.
///
/// Inject this into repositories or data-sources that only ever call
/// authenticated endpoints — it removes the repetitive `auth: true` argument
/// and makes the intent of the caller obvious at a glance.
///
/// ### Usage
/// ```dart
/// // Wiring (e.g. via get_it):
/// getIt.registerLazySingleton(() => AuthorizedHttpClient());
///
/// // In a repository:
/// final _http = getIt<AuthorizedHttpClient>();
/// final list  = await _http.getJsonList('/invoices');
/// final item  = await _http.postJson('/invoices', body: {...});
/// ```
class AuthorizedHttpClient {
  /// Creates an [AuthorizedHttpClient].
  ///
  /// Pass an existing [base] client to share the underlying socket pool
  /// (recommended when multiple repositories use the same connection pool).
  /// If omitted, a new [HttpClient] is created.
  AuthorizedHttpClient({HttpClient? base}) : _base = base ?? HttpClient();

  /// Alternative factory — useful when your DI container exposes
  /// an [HttpClient] positionally.
  factory AuthorizedHttpClient.fromBase(HttpClient base) =>
      AuthorizedHttpClient(base: base);

  final HttpClient _base;

  // ── Throwing variants ──────────────────────────────────────────────────────

  /// Authenticated GET → [Map].
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? query,
  }) => _base.getJson(path, query: query, auth: true);

  /// Authenticated GET → [List].
  Future<List<dynamic>> getJsonList(
    String path, {
    Map<String, dynamic>? query,
  }) => _base.getJsonList(path, query: query, auth: true);

  /// Authenticated POST.
  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
  }) => _base.postJson(path, body: body, auth: true);

  /// Authenticated PUT.
  Future<Map<String, dynamic>> putJson(
    String path, {
    Map<String, dynamic>? body,
  }) => _base.putJson(path, body: body, auth: true);

  /// Authenticated PATCH.
  Future<Map<String, dynamic>> patchJson(
    String path, {
    Map<String, dynamic>? body,
  }) => _base.patchJson(path, body: body, auth: true);

  /// Authenticated DELETE.
  Future<Map<String, dynamic>> deleteJson(
    String path, {
    Map<String, dynamic>? body,
  }) => _base.deleteJson(path, body: body, auth: true);

  /// Authenticated multipart POST (file uploads).
  ///
  /// [fields] — string key/value pairs sent as form fields.
  /// [files]  — map of field-name → [File]? (null entries are skipped).
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required Map<String, String> fields,
    Map<String, File?> files = const {},
  }) => _base.postMultipart(path, fields: fields, files: files, auth: true);

  // ── Non-throwing (safe) variants ───────────────────────────────────────────

  /// Like [getJson] but returns [ApiResult] — no try/catch needed.
  Future<ApiResult<Map<String, dynamic>>> safeGetJson(
    String path, {
    Map<String, dynamic>? query,
  }) => _base.safeGetJson(path, query: query, auth: true);

  /// Like [postJson] but returns [ApiResult].
  Future<ApiResult<Map<String, dynamic>>> safePostJson(
    String path, {
    Map<String, dynamic>? body,
  }) => _base.safePostJson(path, body: body, auth: true);

  /// Like [putJson] but returns [ApiResult].
  Future<ApiResult<Map<String, dynamic>>> safePutJson(
    String path, {
    Map<String, dynamic>? body,
  }) => _base.safePutJson(path, body: body, auth: true);

  /// Like [patchJson] but returns [ApiResult].
  Future<ApiResult<Map<String, dynamic>>> safePatchJson(
    String path, {
    Map<String, dynamic>? body,
  }) => _base.safePatchJson(path, body: body, auth: true);

  /// Like [deleteJson] but returns [ApiResult].
  Future<ApiResult<Map<String, dynamic>>> safeDeleteJson(
    String path, {
    Map<String, dynamic>? body,
  }) => _base.safeDeleteJson(path, body: body, auth: true);

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  /// Closes the underlying [HttpClient] and releases the socket pool.
  void close() => _base.close();
}
