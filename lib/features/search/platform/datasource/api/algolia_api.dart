import 'package:pond/core/network/api_client.dart';
import 'package:pond/core/result/result.dart';
import 'package:pond/features/search/platform/models/algolia_search_dto.dart';
import 'package:pond/features/search/platform/models/search_order.dart';

/// Thin wrapper over the Algolia Hacker News search API. It only talks to
/// the network and returns DTOs. Mapping and caching live in the repository.
class AlgoliaApi {
  const AlgoliaApi(this._client);

  final ApiClient _client;

  /// Algolia pages are zero-based and each search is capped at 1,000 results.
  static const int defaultHitsPerPage = 30;

  /// One page of story matches for [query].
  Future<Result<AlgoliaSearchDto>> search({
    required String query,
    required SearchOrder order,
    int page = 0,
    int hitsPerPage = defaultHitsPerPage,
  }) {
    return _client.get<AlgoliaSearchDto>(
      _path(order),
      query: {
        'query': query,
        'tags': 'story',
        'page': '$page',
        'hitsPerPage': '$hitsPerPage',
      },
      decode: AlgoliaSearchDto.fromJson,
    );
  }

  static String _path(SearchOrder order) => switch (order) {
    SearchOrder.relevance => 'search',
    SearchOrder.newest => 'search_by_date',
  };
}
