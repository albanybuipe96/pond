import 'package:pond/core/result/result.dart';

/// Simple persistent settings. Reads are synchronous (served from a cache
/// loaded at startup); writes are async and can fail.
abstract interface class KeyValueStore {
  String? getString(String key);
  int? getInt(String key);
  double? getDouble(String key);
  bool? getBool(String key);
  List<String>? getStringList(String key);
  bool containsKey(String key);

  Future<Result<void>> setString(String key, String value);
  Future<Result<void>> setInt(String key, int value);
  Future<Result<void>> setDouble(String key, double value);
  Future<Result<void>> setBool(String key, bool value);
  Future<Result<void>> setStringList(String key, List<String> value);
  Future<Result<void>> remove(String key);
}