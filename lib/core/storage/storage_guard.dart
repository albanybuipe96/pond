import 'package:pond/core/errors/app_failure.dart';
import 'package:pond/core/result/result.dart';

/// Runs a storage operation and turns any exception into a [StorageFailure],
/// so databases and preferences report errors the same way the http client does.
Future<Result<T>> guardStorage<T>(Future<T> Function() action) async {
  try {
    return Success<T>(await action());
  } catch (e, s) {
    return Failure<T>(
      StorageFailure(
        'Storage operation failed',
        cause: e,
        stackTrace: s,
      ),
    );
  }
}
