import 'package:pond/core/result/result.dart';
import 'package:pond/core/storage/key_value_store.dart';
import 'package:ripple/ripple.dart';

/// Lets a [PersistedSignal] keep its value in Pond's [KeyValueStore].
class KeyValueStoreAdapter extends Store {
  const KeyValueStoreAdapter(this._store);

  final KeyValueStore _store;

  @override
  Future<String?> read(String key) async => _store.getString(key);

  @override
  Future<void> write(String key, String value) async =>
      _throwOnFailure(await _store.setString(key, value));

  @override
  Future<void> delete(String key) async =>
      _throwOnFailure(await _store.remove(key));

  /// PersistedSignal reports failures through onError only if a write throws,
  /// so a failed Result must become an exception here.
  void _throwOnFailure(Result<void> result) {
    if (result case Failure<void>(:final failure)) {
      Error.throwWithStackTrace(
        failure,
        failure.stackTrace ?? StackTrace.current,
      );
    }
  }
}