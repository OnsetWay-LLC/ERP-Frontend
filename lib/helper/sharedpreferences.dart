import 'package:shared_preferences/shared_preferences.dart';

/// Singleton helper around [SharedPreferences] for storing non-sensitive,
/// lightweight app state (UI settings, locale, onboarding flags, etc.).
///
/// **Not for sensitive data** — use [SecureStorageHelper] for tokens, PINs,
/// or personal information.
///
/// ### Initialization
/// Call [init] once at app startup before any read/write:
/// ```dart
/// await SharedPreferencesHelper.instance.init();
/// ```
///
/// ### Usage
/// ```dart
/// final prefs = SharedPreferencesHelper.instance;
///
/// await prefs.setString('locale', 'ar');
/// final locale = prefs.getString('locale', defaultValue: 'en');
///
/// await prefs.setBool('onboardingDone', true);
/// final done = prefs.getBool('onboardingDone', defaultValue: false);
/// ```
class SharedPreferencesHelper {
  SharedPreferencesHelper._();

  static final SharedPreferencesHelper instance = SharedPreferencesHelper._();

  SharedPreferences? _prefs;

  // ---------------------------------------------------------------------------
  // Initialization
  // ---------------------------------------------------------------------------

  /// Must be called once before any other method — typically in `main()`.
  ///
  /// Calling a read or write before [init] throws [StateError].
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// `true` after [init] has completed successfully.
  bool get isInitialized => _prefs != null;

  // ---------------------------------------------------------------------------
  // Write
  // ---------------------------------------------------------------------------

  Future<void> setString(String key, String value) async =>
      _prefs!.setString(key, value);

  Future<void> setInt(String key, int value) async =>
      _prefs!.setInt(key, value);

  Future<void> setBool(String key, bool value) async =>
      _prefs!.setBool(key, value);

  Future<void> setDouble(String key, double value) async =>
      _prefs!.setDouble(key, value);

  Future<void> setStringList(String key, List<String> value) async =>
      _prefs!.setStringList(key, value);

  // ---------------------------------------------------------------------------
  // Read  (synchronous after init — SharedPreferences caches in memory)
  // ---------------------------------------------------------------------------

  /// Returns the stored [String] or [defaultValue] if the key is absent.
  String getString(String key, {String defaultValue = ''}) =>
      _ensure().getString(key) ?? defaultValue;

  /// Returns the stored [int] or [defaultValue] if the key is absent.
  int getInt(String key, {int defaultValue = 0}) =>
      _ensure().getInt(key) ?? defaultValue;

  /// Returns the stored [bool] or [defaultValue] if the key is absent.
  bool getBool(String key, {bool defaultValue = false}) =>
      _ensure().getBool(key) ?? defaultValue;

  /// Returns the stored [double] or [defaultValue] if the key is absent.
  double getDouble(String key, {double defaultValue = 0.0}) =>
      _ensure().getDouble(key) ?? defaultValue;

  /// Returns the stored [List<String>] or [defaultValue] if the key is absent.
  List<String> getStringList(
    String key, {
    List<String> defaultValue = const [],
  }) => _ensure().getStringList(key) ?? defaultValue;

  // ---------------------------------------------------------------------------
  // Inspection
  // ---------------------------------------------------------------------------

  /// Returns `true` if [key] exists in the store.
  bool containsKey(String key) => _ensure().containsKey(key);

  /// Returns all stored keys.
  Set<String> getKeys() => _ensure().getKeys();

  // ---------------------------------------------------------------------------
  // Delete
  // ---------------------------------------------------------------------------

  /// Removes a single [key]. Safe to call when the key does not exist.
  Future<void> remove(String key) async => _prefs!.remove(key);

  /// Removes all keys — use with caution.
  Future<void> clearAll() async => _prefs!.clear();

  // ---------------------------------------------------------------------------
  // Private
  // ---------------------------------------------------------------------------

  SharedPreferences _ensure() {
    if (_prefs == null) {
      throw StateError(
        'SharedPreferencesHelper is not initialized. '
        'Call await SharedPreferencesHelper.instance.init() in main() first.',
      );
    }
    return _prefs!;
  }
}
