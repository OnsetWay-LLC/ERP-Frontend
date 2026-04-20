/// HTTP header builder for the ERP network layer.
///
/// All requests in this project are assembled through [buildHeaders] to ensure
/// a consistent, centralised place to add global headers (Accept, X-App-Version,
/// etc.) without touching every call-site.
class Headers {
  Headers._();

  /// Builds the HTTP headers map for a request.
  ///
  /// [token]  — JWT bearer token. Pass `null` for unauthenticated endpoints.
  /// [isJson] — when `true`, adds `Content-Type: application/json`. Set to
  ///            `false` for multipart/form-data requests so the boundary is
  ///            determined automatically by the HTTP client.
  static Map<String, String> buildHeaders(
    String? token, {
    bool isJson = true,
  }) {
    return <String, String>{
      if (isJson) 'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
}
