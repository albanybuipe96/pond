import '../errors/app_failure.dart';

/// The outcome of an operation that can fail: a value or an [AppFailure].
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;

  bool get isFailure => this is Failure<T>;

  /// The value when successful, otherwise null.
  T? get valueOrNull => switch (this) {
        Success<T>(data:final value) => value,
        Failure<T>() => null,
      };

  /// Collapse both cases into one value; the caller must handle both.
  R when<R>({
    required R Function(T value) onSuccess,
    required R Function(AppFailure failure) onFailure,
  }) =>
      switch (this) {
        Success<T>(data:final value) => onSuccess(value),
        Failure<T>(:final failure) => onFailure(failure),
      };

  /// Transform the data, passing a failure through untouched.
  Result<R> map<R>(R Function(T value) transform) => switch (this) {
        Success<T>(data:final value) => Success<R>(transform(value)),
        Failure<T>(:final failure) => Failure<R>(failure),
      };
}

final class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;
}

final class Failure<T> extends Result<T> {
  const Failure(this.failure);

  final AppFailure failure;
}
