/// One step of the database schema. Features declare their own migrations;
/// lib/app collects them and hands the list to [AppDatabase.open].
class Migration {
  const Migration({required this.version, required this.statements});

  /// Unique across the whole app. Applied in ascending order.
  final int version;

  /// SQL statements run in order, e.g. CREATE TABLE ...
  final List<String> statements;
}