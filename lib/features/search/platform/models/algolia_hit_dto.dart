/// One hit from Algolia's HN search, in its own field names.
///
/// Only [objectId] is required: link-less posts have no url, jobs have no
/// points, and deleted items can lose their title.
class AlgoliaHitDto {
  const AlgoliaHitDto({
    required this.objectId,
    this.title,
    this.url,
    this.author,
    this.points,
    this.numComments,
    this.createdAtI,
    this.storyText,
    this.tags = const [],
  });

  /// Throws if [json] is not an object with a string `objectID`. The http
  /// client turns any exception from its decode callback into a ParseFailure.
  factory AlgoliaHitDto.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw FormatException('Expected a JSON object, got ${json.runtimeType}');
    }
    final objectId = json['objectID'];
    if (objectId is! String) {
      throw const FormatException('Hit has no objectID');
    }
    final tags = json['_tags'];
    return AlgoliaHitDto(
      objectId: objectId,
      title: json['title'] as String?,
      url: json['url'] as String?,
      author: json['author'] as String?,
      points: json['points'] as int?,
      numComments: json['num_comments'] as int?,
      createdAtI: json['created_at_i'] as int?,
      storyText: json['story_text'] as String?,
      tags: tags is List ? tags.whereType<String>().toList() : const [],
    );
  }

  /// The Hacker News item id, as a string. Matches the official API's id.
  final String objectId;

  final String? title;
  final String? url;
  final String? author;
  final int? points;
  final int? numComments;

  /// Creation time in Unix seconds.
  final int? createdAtI;

  /// The body as HTML (Ask HN and similar).
  final String? storyText;

  /// 'story', 'comment', 'poll', 'job', 'ask_hn', 'show_hn', 'author_x', ...
  final List<String> tags;

  /// The wire format, so the cache holds exactly what the API sent.
  Map<String, Object?> toJson() => {
        'objectID': objectId,
        if (title != null) 'title': title,
        if (url != null) 'url': url,
        if (author != null) 'author': author,
        if (points != null) 'points': points,
        if (numComments != null) 'num_comments': numComments,
        if (createdAtI != null) 'created_at_i': createdAtI,
        if (storyText != null) 'story_text': storyText,
        '_tags': tags,
      };
}
