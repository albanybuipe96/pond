import 'package:pond/core/errors/app_failure.dart';

abstract final class FeedStrings {
  static const title = 'Pond';
  static const sortTooltip = 'Sort';
  static const searchTooltip = 'Search (coming soon)';
  static const retry = 'Retry';
  static const dismiss = 'Dismiss';
  static const toTop = 'Back to top';
  static const loadFailed = "Couldn't load the feed";
  static const endOfFeed = "You're all caught up";
  static const cannotOpen = "Couldn't open that link";
  static const jobLabel = 'Job';
  static const textPostLabel = 'Text post';

  static String comments(int count) =>
      count == 1 ? '1 comment' : '$count comments';

  static String failure(AppFailure failure) => switch (failure) {
        NetworkFailure(isTimeout: true) => 'The request timed out.',
        NetworkFailure() => 'No connection to Hacker News.',
        ServerFailure(:final statusCode) =>
          'Hacker News answered with an error ($statusCode).',
        ParseFailure() => 'Got a response we could not read.',
        StorageFailure() => 'Could not read local storage.',
        UnknownFailure() => 'Something went wrong.',
      };
}
