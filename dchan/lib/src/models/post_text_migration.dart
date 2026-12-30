import 'package:angel3_migration/angel3_migration.dart';
import 'package:angel3_orm/angel3_orm.dart';

/// Lets the posts of a board created before version 6.1.0 be longer than 255
/// characters.
///
/// A migration that has run is not run again, so changing the model alone
/// does not change the table of an existing board. On a new one, the column is
/// of this type already.
class PostTextMigration extends Migration {
  @override
  void up(Schema schema) {
    schema.alter('posts', (table) {
      table.changeColumnType('text', ColumnType.text);
    });
  }

  /// Keeps the type, as longer posts would not fit in the former one.
  @override
  void down(Schema schema) {}
}
