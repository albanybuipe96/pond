/// Text for a story row, shared by every list that shows stories.
abstract final class StoryStrings {
  static const jobLabel = 'Job';
  static const textPostLabel = 'Text post';
  static const cannotOpen = "Couldn't open that link";

  static String comments(int count) =>
      count == 1 ? '1 comment' : '$count comments';
}
