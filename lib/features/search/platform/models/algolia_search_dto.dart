import 'package:pond/features/search/platform/models/algolia_hit_dto.dart';

/// One page of Algolia results with its paging envelope.
class AlgoliaSearchDto {
  const AlgoliaSearchDto({
    required this.hits,
    required this.page,
    required this.nbPages,
    required this.nbHits,
    required this.hitsPerPage,
  });

  /// Throws if [json] is not an object with a list of hits and integer
  /// paging fields.
  factory AlgoliaSearchDto.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw FormatException('Expected a JSON object, got ${json.runtimeType}');
    }
    final hits = json['hits'];
    final page = json['page'];
    final nbPages = json['nbPages'];
    final nbHits = json['nbHits'];
    final hitsPerPage = json['hitsPerPage'];
    if (hits is! List ||
        page is! int ||
        nbPages is! int ||
        nbHits is! int ||
        hitsPerPage is! int) {
      throw const FormatException('Search response is missing paging fields');
    }
    return AlgoliaSearchDto(
      hits: hits.map(AlgoliaHitDto.fromJson).toList(),
      page: page,
      nbPages: nbPages,
      nbHits: nbHits,
      hitsPerPage: hitsPerPage,
    );
  }

  final List<AlgoliaHitDto> hits;

  /// Zero-based index of this page.
  final int page;

  /// Algolia caps every search at 1,000 results, so this is never larger
  /// than ceil(1000 / hitsPerPage), however many matches there really are.
  final int nbPages;
  final int nbHits;
  final int hitsPerPage;

  /// Whether another page can be asked for. Paging past the cap returns an
  /// empty page, so an empty one also ends the list.
  bool get hasMore => hits.isNotEmpty && page + 1 < nbPages;

  /// The wire format, so the cache holds exactly what the API sent.
  Map<String, Object?> toJson() => {
        'hits': [for (final hit in hits) hit.toJson()],
        'page': page,
        'nbPages': nbPages,
        'nbHits': nbHits,
        'hitsPerPage': hitsPerPage,
      };
}
