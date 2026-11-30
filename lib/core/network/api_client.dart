import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:pond/core/errors/app_failure.dart';
import 'package:pond/core/network/api_config.dart';
import 'package:pond/core/network/retry_policy.dart';
import 'package:pond/core/result/result.dart';

/// Turns decoded JSON (a Map, List, String, num, bool or null) into a model.
typedef Decode<T> = T Function(Object? json);

typedef LogCallback = void Function(String message);

enum HttpMethod {
  get('GET'),
  put('PUT'),
  post('POST'),
  delete('DELETE');

  const HttpMethod(this.value);

  final String value;
}

class ApiClient {
  ApiClient({
    required ApiConfig config,
    http.Client? client,
    RetryPolicy retryPolicy = const RetryPolicy(),
    LogCallback? log,
  })  : _config = config,
        _client = client ?? http.Client(),
        _retryPolicy = retryPolicy,
        _log = log;

  final ApiConfig _config;
  final http.Client _client;
  final RetryPolicy _retryPolicy;
  final LogCallback? _log;

  /// GET is the only verb that retries, because it is safe to repeat.
  Future<Result<T>> get<T>(
    String path, {
    Map<String, String>? query,
    Map<String, String>? headers,
    required Decode<T> decode,
  }) async {
    var retries = 0;
    while (true) {
      final result = await _send<T>(
        HttpMethod.get,
        path,
        query: query,
        headers: headers,
        decode: decode,
      );
      if (result case Failure<T>(:final failure)
          when retries < _retryPolicy.maxRetries &&
              _retryPolicy.shouldRetry(failure)) {
        await Future<void>.delayed(_retryPolicy.delayFor(retries));
        retries++;
        continue;
      }
      return result;
    }
  }

  Future<Result<T>> post<T>(
    String path, {
    Object? body,
    Map<String, String>? query,
    Map<String, String>? headers,
    required Decode<T> decode,
  }) {
    return _send<T>(
        HttpMethod.post,
        path,
        body: body,
        query: query,
        headers: headers,
        decode: decode,
      );
  }

  Future<Result<T>> put<T>(
    String path, {
    Object? body,
    Map<String, String>? query,
    Map<String, String>? headers,
    required Decode<T> decode,
  }) =>
      _send<T>(HttpMethod.put, path,
          body: body, query: query, headers: headers, decode: decode);

  Future<Result<T>> delete<T>(
    String path, {
    Object? body,
    Map<String, String>? query,
    Map<String, String>? headers,
    required Decode<T> decode,
  }) =>
      _send<T>(HttpMethod.delete, path,
          body: body, query: query, headers: headers, decode: decode);

  void close() => _client.close();

  Future<Result<T>> _send<T>(
    HttpMethod method,
    String path, {
    Object? body,
    Map<String, String>? query,
    Map<String, String>? headers,
    required Decode<T> decode,
  }) async {
    final uri = _buildUri(path, query);
    final request = http.Request(method.value, uri)
      ..headers.addAll({..._config.defaultHeaders, ...?headers});
    if (body != null) {
      request.headers.putIfAbsent('Content-Type', () => 'application/json');
      request.body = jsonEncode(body);
    }

    _log?.call('--> $method $uri');
    final stopwatch = Stopwatch()..start();
    try {
      final response = await http.Response.fromStream(
        await _client.send(request),
      ).timeout(_config.timeout);
      _log?.call(
        '<-- ${response.statusCode} $uri (${stopwatch.elapsedMilliseconds} ms)',
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return Failure<T>(ServerFailure(
          'Request failed with status ${response.statusCode}',
          statusCode: response.statusCode,
        ));
      }
      return _decodeBody<T>(response, decode);
    } on TimeoutException catch (e, s) {
      _log?.call('<-- timeout $uri');
      return Failure<T>(NetworkFailure(
        'Request timed out',
        cause: e,
        stackTrace: s,
        isTimeout: true,
      ));
    } on IOException catch (e, s) {
      _log?.call('<-- network error $uri');
      return Failure<T>(NetworkFailure(
        'Could not reach the server',
        cause: e,
        stackTrace: s,
      ));
    } on http.ClientException catch (e, s) {
      _log?.call('<-- network error $uri');
      return Failure<T>(NetworkFailure(
        'Could not reach the server',
        cause: e,
        stackTrace: s,
      ));
    } catch (e, s) {
      _log?.call('<-- unexpected error $uri');
      return Failure<T>(UnknownFailure(
        'Unexpected error',
        cause: e,
        stackTrace: s,
      ));
    }
  }

  /// Any exception here, from bad JSON or from [decode], is a ParseFailure.
  Result<T> _decodeBody<T>(http.Response response, Decode<T> decode) {
    try {
      final Object? json = response.bodyBytes.isEmpty
          ? null
          : jsonDecode(utf8.decode(response.bodyBytes));
      return Success<T>(decode(json));
    } catch (e, s) {
      return Failure<T>(ParseFailure(
        'Could not decode the response',
        cause: e,
        stackTrace: s,
      ));
    }
  }

  Uri _buildUri(String path, Map<String, String>? query) {
    final base = _config.baseUrl;
    final basePath = base.path.endsWith('/')
        ? base.path.substring(0, base.path.length - 1)
        : base.path;
    final relative = path.startsWith('/') ? path : '/$path';
    return base.replace(
      path: '$basePath$relative',
      queryParameters: (query == null || query.isEmpty) ? null : query,
    );
  }
}
