/// Every way an operation can fail, as data rather than a thrown exception.
/// Sealed so a switch over it is checked for completeness by the compiler.
sealed class AppFailure {
  const AppFailure(this.message, {this.cause, this.stackTrace});

  /// Human-readable summary, safe to log. UI text belongs in ux/resources.
  final String message;

  /// The original exception or error, kept for logging and debugging.
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() => '$runtimeType: $message';
}

/// No connection, DNS failure, or a timeout.
final class NetworkFailure extends AppFailure {
  const NetworkFailure(
      super.message, {
        super.cause,
        super.stackTrace,
        this.isTimeout = false,
      });

  final bool isTimeout;
}

/// The server answered, but with a non-success status code.
final class ServerFailure extends AppFailure {
  const ServerFailure(
      super.message, {
        required this.statusCode,
        super.cause,
        super.stackTrace,
      });

  final int statusCode;
}

/// The response arrived but could not be decoded into the expected shape.
final class ParseFailure extends AppFailure {
  const ParseFailure(super.message, {super.cause, super.stackTrace});
}

/// Database or shared-preferences trouble.
final class StorageFailure extends AppFailure {
  const StorageFailure(super.message, {super.cause, super.stackTrace});
}

/// Anything that does not fit the categories above.
final class UnknownFailure extends AppFailure {
  const UnknownFailure(super.message, {super.cause, super.stackTrace});
}