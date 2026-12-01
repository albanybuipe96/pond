import 'package:pond/core/errors/app_failure.dart';
import 'package:pond/features/search/platform/models/search_order.dart';

abstract final class SearchStrings {
  static const hint = 'Search Hacker News';
  static const clearTooltip = 'Clear';
  static const retry = 'Retry';

  static const recent = 'Recent';
  static const clearAll = 'Clear all';
  static const removeTooltip = 'Remove';

  static const emptyTitle = 'Search Hacker News';
  static const emptyDetail = 'Find stories by keyword.';

  static const noResultsTitle = 'No results';
  static String noResultsDetail(String query) => 'Nothing matched "$query".';

  static const loadFailed = "Couldn't run that search";
  static const loadMoreFailed = "Couldn't load more results";
  static const endOfResults = 'End of results';

  static String order(SearchOrder order) => switch (order) {
        SearchOrder.relevance => 'Relevance',
        SearchOrder.newest => 'Newest',
      };

  static String results(int count) =>
      count == 1 ? '1 result' : '$count results';

  static String failure(AppFailure failure) => switch (failure) {
        NetworkFailure(isTimeout: true) => 'The request timed out.',
        NetworkFailure() => 'No connection to Hacker News search.',
        ServerFailure(:final statusCode) =>
          'Search answered with an error ($statusCode).',
        ParseFailure() => 'Got a response we could not read.',
        StorageFailure() => 'Could not read local storage.',
        UnknownFailure() => 'Something went wrong.',
      };
}
