import 'dart:async';

import 'package:angel3_orm/angel3_orm.dart';
import 'package:dchan/models.dart';

/// Keeps posts and attachments in memory, so that the tests need no database.
///
/// It only knows the queries that the board makes, and does not run their SQL:
/// it cannot tell whether PostgreSQL would accept them.
class MemoryExecutor extends QueryExecutor {
  /// An attachment of this name fails to be saved.
  static const failingFilename = 'fail.png';

  static final _condition = RegExp(
    r'"?(id|in_reply_to|user_hash|post_id)"?\s*(=|IN)\s*'
    r'\(?\s*(@\w+|-?\d+)',
  );

  var posts = <Map<String, dynamic>>[];
  var attachments = <Map<String, dynamic>>[];
  var _lastId = 0;

  @override
  Dialect get dialect => const PostgreSQLDialect();

  @override
  Future<T> transaction<T>(FutureOr<T> Function(QueryExecutor) f) async {
    var (oldPosts, oldAttachments) = ([...posts], [...attachments]);
    try {
      return await f(this);
    } catch (_) {
      posts = oldPosts;
      attachments = oldAttachments;
      rethrow;
    }
  }

  @override
  Future<List<List>> query(
    String tableName,
    String query,
    Map<String, dynamic> substitutionValues, {
    String returningQuery = '',
    String resultQuery = '',
    List<String> returningFields = const [],
  }) async {
    var isPost = !tableName.contains('attachments');
    var table = isPost ? posts : attachments;
    var fields = isPost ? PostQuery().fields : AttachmentQuery().fields;
    List toRow(Map row) => [for (var field in fields) row[field]];

    if (query.contains('INSERT')) {
      if (substitutionValues['filename'] == failingFilename) {
        throw StateError('The attachment cannot be saved.');
      }
      var row = {...substitutionValues, 'id': ++_lastId};
      table.add(row);
      return [toRow(row)];
    }

    // The attachments of posts, which the ORM matches to their post.
    if (!isPost) return table.map(toRow).toList();

    var condition = _condition.firstMatch(query.split('WHERE').last);
    if (condition == null) throw UnsupportedError(query);
    var operand = condition[3]!;
    var value = operand.startsWith('@')
        ? substitutionValues[operand.substring(1)]
        : operand;
    return [
      for (var row in table)
        if ('${row[condition[1]]}' == '$value') toRow(row),
    ];
  }
}
