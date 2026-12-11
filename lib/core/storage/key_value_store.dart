import 'package:shared_preferences/shared_preferences.dart';

/// The narrow persistence port the data layer talks to.
///
/// Keeping it this small means the repository can be tested against memory
/// without any platform channel.
abstract interface class KeyValueStore {
  Future<String?> readString(String key);

  Future<void> writeString(String key, String value);
}

/// The store the running app uses.
final class SharedPreferencesStore implements KeyValueStore {
  SharedPreferencesStore._(this._preferences);

  static Future<SharedPreferencesStore> open() async =>
      SharedPreferencesStore._(await SharedPreferences.getInstance());

  final SharedPreferences _preferences;

  @override
  Future<String?> readString(String key) async => _preferences.getString(key);

  @override
  Future<void> writeString(String key, String value) async {
    await _preferences.setString(key, value);
  }
}

/// A store that lives only as long as the object: used by tests, and as the
/// fallback when the platform store is unavailable.
final class InMemoryKeyValueStore implements KeyValueStore {
  InMemoryKeyValueStore([Map<String, String>? seed]) : _values = {...?seed};

  final Map<String, String> _values;

  @override
  Future<String?> readString(String key) async => _values[key];

  @override
  Future<void> writeString(String key, String value) async {
    _values[key] = value;
  }
}
