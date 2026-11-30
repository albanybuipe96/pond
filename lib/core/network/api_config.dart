/// Settings for one API. Create one config (and one client) per backend.
class ApiConfig {
  const ApiConfig({
    required this.baseUrl,
    this.defaultHeaders = const {},
    this.timeout = const Duration(seconds: 10),
  });

  final Uri baseUrl;
  final Map<String, String> defaultHeaders;

  /// Covers the whole request, including reading the response body.
  final Duration timeout;
}