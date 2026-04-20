import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Manages auth token + role using flutter_secure_storage.
///
/// Platform-specific backends:
///  • Android  — EncryptedSharedPreferences (AES-256)
///  • iOS/macOS — Keychain
///  • Windows   — Windows Credential Manager
///  • Linux     — libsecret (GNOME Keyring)
class TokenHelper {
  TokenHelper._();
  static final TokenHelper instance = TokenHelper._();

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.unlocked),
    mOptions: MacOsOptions(),
    wOptions: WindowsOptions(),
    lOptions: LinuxOptions(),
  );

  static const _tokenKey = 'auth_token';
  static const _roleKey = 'auth_role';

  // In-memory cache — avoids repeated async reads within a session
  String? _tokenCache;
  String? _roleCache;

  Future<void> saveSession({
    required String token,
    required String role,
  }) async {
    _tokenCache = token;
    _roleCache = role;
    await Future.wait([
      _storage.write(key: _tokenKey, value: token),
      _storage.write(key: _roleKey, value: role),
    ]);
  }

  Future<String?> read() async {
    if (_tokenCache != null) return _tokenCache;
    _tokenCache = await _storage.read(key: _tokenKey);
    return _tokenCache;
  }

  Future<String?> readRole() async {
    if (_roleCache != null) return _roleCache;
    _roleCache = await _storage.read(key: _roleKey);
    return _roleCache;
  }

  Future<void> clear() async {
    _tokenCache = null;
    _roleCache = null;
    await Future.wait([
      _storage.delete(key: _tokenKey),
      _storage.delete(key: _roleKey),
    ]);
  }
}
