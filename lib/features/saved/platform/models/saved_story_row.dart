/// One saved story as stored: the `saved_stories` columns plus its tags
/// (from `saved_tags`). Times are milliseconds since the epoch.
class SavedStoryRow {
  const SavedStoryRow({
    required this.storyId,
    required this.title,
    required this.author,
    required this.score,
    required this.commentCount,
    required this.postedAtMs,
    required this.type,
    required this.savedAtMs,
    this.url,
    this.body,
    this.note = '',
    this.tags = const [],
  });

  /// [tags] come from the other table, so the caller passes them in.
  factory SavedStoryRow.fromMap(
    Map<String, Object?> map, {
    List<String> tags = const [],
  }) =>
      SavedStoryRow(
        storyId: map['story_id']! as int,
        title: map['title']! as String,
        url: map['url'] as String?,
        body: map['body'] as String?,
        author: map['author']! as String,
        score: map['score']! as int,
        commentCount: map['comment_count']! as int,
        postedAtMs: map['posted_at']! as int,
        type: map['type']! as String,
        savedAtMs: map['saved_at']! as int,
        note: (map['note'] as String?) ?? '',
        tags: tags,
      );

  final int storyId;
  final String title;
  final String? url;
  final String? body;
  final String author;
  final int score;
  final int commentCount;
  final int postedAtMs;

  /// A StoryType name.
  final String type;
  final int savedAtMs;
  final String note;
  final List<String> tags;

  /// The `saved_stories` columns only. Tags are written separately.
  Map<String, Object?> toMap() => {
        'story_id': storyId,
        'title': title,
        'url': url,
        'body': body,
        'author': author,
        'score': score,
        'comment_count': commentCount,
        'posted_at': postedAtMs,
        'type': type,
        'saved_at': savedAtMs,
        'note': note,
      };
}
