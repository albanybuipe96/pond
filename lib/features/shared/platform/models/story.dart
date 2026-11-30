enum StoryType { story, job, poll }

/// A Hacker News post as the rest of the app sees it. It knows nothing about
/// the wire format; feed maps its DTO to this, and saved maps its rows.
class Story {
  const Story({
    required this.id,
    required this.title,
    required this.author,
    required this.score,
    required this.commentCount,
    required this.postedAt,
    this.url,
    this.text,
    this.type = StoryType.story,
  });

  final int id;
  final String title;

  /// Null for text posts such as Ask HN.
  final String? url;

  /// The post body, for Ask HN and similar. Null for link posts.
  final String? text;

  final String author;
  final int score;
  final int commentCount;
  final DateTime postedAt;
  final StoryType type;

  // Value equality, so a signal holding a Story does not notify when an
  // identical Story is set again.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Story &&
          other.id == id &&
          other.title == title &&
          other.url == url &&
          other.text == text &&
          other.author == author &&
          other.score == score &&
          other.commentCount == commentCount &&
          other.postedAt == postedAt &&
          other.type == type;

  @override
  int get hashCode => Object.hash(
        id,
        title,
        url,
        text,
        author,
        score,
        commentCount,
        postedAt,
        type,
      );
}
