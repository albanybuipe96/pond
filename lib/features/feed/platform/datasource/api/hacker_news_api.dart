import 'package:pond/core/network/api_client.dart';
import 'package:pond/core/result/result.dart';
import 'package:pond/features/feed/platform/models/hn_item_dto.dart';
import 'package:pond/features/shared/platform/models/feed_category.dart';

/// Thin wrapper over the Hacker News Firebase API. It only talks to the
/// network and returns DTOs. Mapping and caching live in the repository.
class HackerNewsApi {
  const HackerNewsApi(this._client);

  final ApiClient _client;

  /// Ids for one list, in ranked order (up to 500 for top/new/best).
  Future<Result<List<int>>> fetchStoryIds(FeedCategory category) {
    return _client.get<List<int>>(
      _listPath(category),
      decode: _decodeIds,
    );
  }

  /// One item by id. HN answers a deleted or unknown id with a literal
  /// `null` body, which is a normal outcome here, so it is Success(null).
  Future<Result<HnItemDto?>> fetchItem(int id) {
    return _client.get<HnItemDto?>(
      'item/$id.json',
      decode: (json) => json == null ? null : HnItemDto.fromJson(json),
    );
  }

  static String _listPath(FeedCategory category) => switch (category) {
    FeedCategory.top => 'topstories.json',
    FeedCategory.newest => 'newstories.json',
    FeedCategory.best => 'beststories.json',
    FeedCategory.ask => 'askstories.json',
    FeedCategory.show => 'showstories.json',
    FeedCategory.jobs => 'jobstories.json',
  };

  static List<int> _decodeIds(Object? json) {
    if (json is! List) {
      throw const FormatException('Expected a JSON array of item ids');
    }
    return json.cast<int>();
  }
}