/// One item from the Hacker News API, in the API's own field names.
///
/// Nearly every field can be missing (a deleted item arrives with almost
/// nothing), so only [id] is required. Unknown fields, such as `kids`, are
/// ignored.
class HnItemDto {
  const HnItemDto({
    required this.id,
    this.type,
    this.by,
    this.time,
    this.title,
    this.url,
    this.text,
    this.score,
    this.descendants,
    this.deleted = false,
    this.dead = false,
  });

  /// Throws if [json] is not an object with an integer id. The http client
  /// turns any exception from its decode callback into a ParseFailure.
  factory HnItemDto.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw FormatException('Expected a JSON object, got ${json.runtimeType}');
    }
    final id = json['id'];
    if (id is! int) {
      throw const FormatException('Item has no integer id');
    }
    return HnItemDto(
      id: id,
      type: json['type'] as String?,
      by: json['by'] as String?,
      time: json['time'] as int?,
      title: json['title'] as String?,
      url: json['url'] as String?,
      text: json['text'] as String?,
      score: json['score'] as int?,
      descendants: json['descendants'] as int?,
      deleted: json['deleted'] == true,
      dead: json['dead'] == true,
    );
  }

  final int id;

  /// 'story', 'job', 'poll', 'comment' or 'pollopt'.
  final String? type;

  /// The author's username.
  final String? by;

  /// Creation time in Unix seconds.
  final int? time;

  final String? title;
  final String? url;

  /// The body as HTML (Ask HN and similar).
  final String? text;

  final int? score;

  /// Total comment count.
  final int? descendants;

  final bool deleted;
  final bool dead;

  /// The same shape the API sends, so the cache holds exactly what came back.
  Map<String, Object?> toJson() => {
    'id': id,
    if (type != null) 'type': type,
    if (by != null) 'by': by,
    if (time != null) 'time': time,
    if (title != null) 'title': title,
    if (url != null) 'url': url,
    if (text != null) 'text': text,
    if (score != null) 'score': score,
    if (descendants != null) 'descendants': descendants,
    if (deleted) 'deleted': true,
    if (dead) 'dead': true,
  };
}