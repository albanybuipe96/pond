import 'package:pond/core/result/result.dart';
import 'package:pond/core/storage/key_value_store.dart';
import 'package:pond/core/storage/storage_guard.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrefsKeyValueStore implements KeyValueStore {
  PrefsKeyValueStore._(this._prefs);

  final SharedPreferencesWithCache _prefs;

  /// Loads the cache from the platform once, at app startup.
  static Future<Result<PrefsKeyValueStore>> create() => guardStorage(() async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    return PrefsKeyValueStore._(prefs);
  });

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  int? getInt(String key) => _prefs.getInt(key);

  @override
  double? getDouble(String key) => _prefs.getDouble(key);

  @override
  bool? getBool(String key) => _prefs.getBool(key);

  @override
  List<String>? getStringList(String key) => _prefs.getStringList(key);

  @override
  bool containsKey(String key) => _prefs.containsKey(key);

  @override
  Future<Result<void>> setString(String key, String value) =>
      guardStorage<void>(() => _prefs.setString(key, value));

  @override
  Future<Result<void>> setInt(String key, int value) =>
      guardStorage<void>(() => _prefs.setInt(key, value));

  @override
  Future<Result<void>> setDouble(String key, double value) =>
      guardStorage<void>(() => _prefs.setDouble(key, value));

  @override
  Future<Result<void>> setBool(String key, bool value) =>
      guardStorage<void>(() => _prefs.setBool(key, value));

  @override
  Future<Result<void>> setStringList(String key, List<String> value) =>
      guardStorage<void>(() => _prefs.setStringList(key, value));

  @override
  Future<Result<void>> remove(String key) =>
      guardStorage<void>(() => _prefs.remove(key));
}