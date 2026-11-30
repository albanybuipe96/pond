
import 'package:pond/core/errors/app_failure.dart';

/// Decides whether, and how long to wait before, a failed GET is retried.
class RetryPolicy {
  const RetryPolicy({
    this.maxRetries = 2,
    this.baseDelay = const Duration(milliseconds: 300),
  });

  const RetryPolicy.none()
      : maxRetries = 0,
        baseDelay = Duration.zero;

  final int maxRetries;
  final Duration baseDelay;

  /// Exponential backoff: 300 ms, 600 ms, 1200 ms, ...
  /// [retryIndex] is zero-based (0 = wait before the first retry).
  Duration delayFor(int retryIndex) => baseDelay * (1 << retryIndex);

  /// Only transient problems are worth retrying; a 4xx will not fix itself.
  bool shouldRetry(AppFailure failure) => switch (failure) {
    NetworkFailure() => true,
    ServerFailure(:final statusCode) => statusCode >= 500,
    _ => false,
  };
}