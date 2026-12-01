import 'package:pond/features/shared/platform/models/story.dart';

/// A story the user kept, with when they saved it, their note and tags.
class SavedStory {
  const SavedStory({
    required this.story,
    required this.savedAt,
    this.note = '',
    this.tags = const [],
  });

  final Story story;
  final DateTime savedAt;

  /// Empty when there is none.
  final String note;
  final List<String> tags;

  SavedStory copyWith({String? note, List<String>? tags}) => SavedStory(
        story: story,
        savedAt: savedAt,
        note: note ?? this.note,
        tags: tags ?? this.tags,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavedStory &&
          other.story == story &&
          other.savedAt == savedAt &&
          other.note == note &&
          _sameTags(other.tags, tags);

  @override
  int get hashCode => Object.hash(story, savedAt, note, Object.hashAll(tags));

  static bool _sameTags(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
