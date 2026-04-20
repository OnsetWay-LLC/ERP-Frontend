import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Singleton helper around [FlutterSecureStorage] for persisting
/// **sensitive data** (tokens, PINs, encryption keys, user credentials).
///
/// Data is stored in the platform's secure enclave:
/// * **Android** — EncryptedSharedPreferences (AES-256 via Jetpack Security).
/// * **iOS**     — Keychain with `unlocked` accessibility so background tasks
///                 can read values without requiring a device unlock.
///
/// An in-memory cache reduces disk reads on hot paths — the cache is
/// invalidated by [delete] and [deleteAll].
///
/// ### Usage
/// ```dart
/// final store = SecureStorageHelper.instance;
///
/// await store.write('refresh_token', value);
/// final token = await store.read('refresh_token');      // String? — null if absent
///
/// await store.delete('refresh_token');
/// await store.deleteAll(); // logout — wipe everything
/// ```
///
/// For the specific case of JWT + role management, prefer the higher-level
/// [TokenHelper] which wraps this class.
class SecureStorageHelper {
  SecureStorageHelper._();

  static final SecureStorageHelper instance = SecureStorageHelper._();

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.unlocked),
  );

  // In-memory cache — reduces repeated disk reads.
  final Map<String, String?> _cache = {};

  // ---------------------------------------------------------------------------
  // Write
  // ---------------------------------------------------------------------------

  /// Writes [value] for [key], updating the in-memory cache immediately.
  Future<void> write(String key, String value) async {
    _cache[key] = value;
    await _storage.write(key: key, value: value);
  }

  /// Writes multiple key-value pairs in parallel.
  ///
  /// More efficient than calling [write] in a loop when persisting a batch
  /// (e.g. saving token + userId + role after login).
  Future<void> writeAll(Map<String, String> entries) async {
    _cache.addAll(entries);
    await Future.wait(
      entries.entries.map((e) => _storage.write(key: e.key, value: e.value)),
    );
  }

  // ---------------------------------------------------------------------------
  // Read
  // ---------------------------------------------------------------------------

  /// Returns the stored value for [key], or `null` if the key does not exist.
  ///
  /// Result is cached after the first disk read.
  Future<String?> read(String key) async {
    if (_cache.containsKey(key)) return _cache[key];
    final value = await _storage.read(key: key);
    _cache[key] = value;
    return value;
  }

  /// Returns the stored value or [defaultValue] if the key is absent.
  Future<String> readOrDefault(String key, String defaultValue) async =>
      (await read(key)) ?? defaultValue;

  /// Returns `true` if [key] exists in secure storage.
  Future<bool> containsKey(String key) async =>
      _cache.containsKey(key) && _cache[key] != null
      ? true
      : await _storage.containsKey(key: key);

  /// Returns all key-value pairs currently in secure storage.
  ///
  /// **Note:** bypasses the in-memory cache to guarantee a fresh read.
  Future<Map<String, String>> readAll() async {
    final all = await _storage.readAll();
    _cache.addAll(all);
    return all;
  }

  // ---------------------------------------------------------------------------
  // Delete
  // ---------------------------------------------------------------------------

  /// Removes [key] from secure storage and the in-memory cache.
  ///
  /// Safe to call when the key does not exist.
  Future<void> delete(String key) async {
    _cache.remove(key);
    await _storage.delete(key: key);
  }

  /// Removes [keys] in parallel.
  Future<void> deleteMany(List<String> keys) async {
    keys.forEach(_cache.remove);
    await Future.wait(keys.map((k) => _storage.delete(key: k)));
  }

  /// Wipes all keys from secure storage and clears the in-memory cache.
  ///
  /// Call on logout to ensure no credentials remain on the device.
  Future<void> deleteAll() async {
    _cache.clear();
    await _storage.deleteAll();
  }

  // ---------------------------------------------------------------------------
  // Cache control
  // ---------------------------------------------------------------------------

  /// Forces the next [read] to fetch from disk instead of memory.
  ///
  /// Useful if another isolate or platform channel may have modified storage.
  void invalidateCache([String? key]) {
    if (key != null) {
      _cache.remove(key);
    } else {
      _cache.clear();
    }
  }
}
