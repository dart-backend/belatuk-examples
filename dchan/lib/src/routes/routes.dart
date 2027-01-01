import 'dart:convert';
import 'dart:math';

import 'package:angel3_framework/angel3_framework.dart';
import 'package:angel3_orm/angel3_orm.dart';
import 'package:angel3_static/angel3_static.dart';
import 'package:angel3_validate/server.dart';
import 'package:crypto/crypto.dart';
import 'package:dchan/models.dart';
import 'package:file/file.dart';
import 'package:markdown/markdown.dart' as markdown;
import 'package:path/path.dart' as p;
import 'package:sanitize_html/sanitize_html.dart';

/// The types of the uploads that are shown in a post, by file extension.
///
/// Uploads are served from the same origin as the board, so a page or an SVG
/// image that a visitor uploads could run scripts as the board. Only types
/// that cannot are listed; any other file can only be downloaded.
const Map<String, String> mediaTypes = {
  '.gif': 'image/gif',
  '.jpeg': 'image/jpeg',
  '.jpg': 'image/jpeg',
  '.png': 'image/png',
  '.webp': 'image/webp',
  '.m4a': 'audio/mp4',
  '.mp3': 'audio/mpeg',
  '.ogg': 'audio/ogg',
  '.wav': 'audio/x-wav',
  '.mov': 'video/quicktime',
  '.mp4': 'video/mp4',
  '.webm': 'video/webm',
};

/// The largest request that can post, with its files: 100 MB, as the framework
/// only allows 10 MB by default. A request is held in memory while it is
/// handled, so mind the memory of the server before raising it.
const int maxUploadSize = 100 * 1024 * 1024;

/// The longest text of a post, in characters. The column has no limit, and
/// anyone can post, so without one a single post could be as large as a request.
const int maxTextLength = 10000;

/// How much of the text of a post the lists of posts show, in characters.
const int excerptLength = 200;

/// The largest `integer` of PostgreSQL, the type of the ids of posts.
const int _maxId = 0x7fffffff;

/// Shortens the text of [post] for a list of posts.
Post _summarize(Post post) {
  var text = post.text ?? '';
  // If there is no text, add some filler text, ex. [image.jpg], [2.png]
  if (text.isEmpty) {
    var names = post.attachments.map((a) => a.filename).join(', ');
    return post.copyWith(text: '${post.attachments.length} File(s) - [$names]');
  }
  if (text.runes.length <= excerptLength) return post;
  // By rune, so that a character such as an emoji is not cut in half.
  var excerpt = String.fromCharCodes(text.runes.take(excerptLength));
  return post.copyWith(text: '$excerpt…');
}

/// GitHub's Markdown, without the syntaxes of raw HTML: a tag, or what looks
/// like one, as `List<int>`, is shown as text.
final markdown.ExtensionSet _markdownSyntaxes = markdown.ExtensionSet(
  [
    ...markdown.ExtensionSet.gitHubWeb.blockSyntaxes,
    // The default ones, but for `HtmlBlockSyntax`.
    const markdown.EmptyBlockSyntax(),
    const markdown.SetextHeaderSyntax(),
    const markdown.HeaderSyntax(),
    const markdown.CodeBlockSyntax(),
    const markdown.BlockquoteSyntax(),
    const markdown.HorizontalRuleSyntax(),
    const markdown.UnorderedListSyntax(),
    const markdown.OrderedListSyntax(),
    const markdown.LinkReferenceDefinitionSyntax(),
    const markdown.ParagraphSyntax(),
  ],
  [
    for (var syntax in markdown.ExtensionSet.gitHubWeb.inlineSyntaxes)
      if (syntax is! markdown.InlineHtmlSyntax) syntax,
  ],
);

/// Renders the Markdown of a post to HTML that is safe to show.
///
/// Anyone can post, so raw HTML is escaped. What Markdown itself makes is
/// sanitized too, as a link may be to `javascript:`: always do so before
/// printing HTML unescaped, as `views/post.jael` does.
String renderMarkdown(String text) {
  var html = markdown.markdownToHtml(
    text,
    extensionSet: _markdownSyntaxes,
    withDefaultBlockSyntaxes: false,
  );
  // The sanitizer removes a `<section>`, which only footnotes are in, with its
  // text, but keeps a `<div>`.
  return sanitizeHtml(
    html
        .replaceAll('<section class="footnotes">', '<div>')
        .replaceAll('</section>', '</div>'),
  );
}

/// The identifier shown on the posts of whoever knows [password].
///
/// It is keyed with [secret], which only the server knows. With a plain hash,
/// anyone could try common passwords until one gives the identifier of a post,
/// and then post as its author.
String hashUser(String password, String secret) =>
    Hmac(sha256, utf8.encode(secret)).convert(utf8.encode(password)).toString();

/// The key of [hashUser], from the configuration.
String _loadHashSecret(Angel app) {
  var secret = app.configuration['user_hash_secret'] as String?;
  if (secret != null && secret.isNotEmpty) return secret;
  if (app.environment.isProduction) {
    throw StateError('Set the DCHAN_HASH_SECRET environment variable.');
  }
  app.logger.warning(
    'DCHAN_HASH_SECRET is not set: using a random key, so the hashes of users '
    'change when the server restarts, and each instance of the server has its '
    'own. Set it, or run a single instance with `-j 1`.',
  );
  var random = Random.secure();
  return base64.encode([for (var i = 0; i < 32; i++) random.nextInt(256)]);
}

/// Loads the replies to the post [id], and the replies to them, oldest first.
///
/// Since version 6.1.0 a reply to a comment is saved as one to its thread, but
/// earlier ones refer to the comment. It makes a query for each level of them.
Future<List<Post>> _loadReplies(QueryExecutor executor, int id) async {
  // A post is only added once, as earlier versions did not check what a reply
  // refers to: two posts may be replies to each other.
  var ids = {id};
  var replies = <Post>[];
  var parents = [id];
  while (parents.isNotEmpty) {
    var query = PostQuery()..where!.inReplyTo.isIn(parents);
    parents = [];
    for (var reply in await query.get(executor)) {
      var replyId = int.parse(reply.id!);
      if (!ids.add(replyId)) continue;
      replies.add(reply);
      parents.add(replyId);
    }
  }
  return replies..sort((a, b) => int.parse(a.id!).compareTo(int.parse(b.id!)));
}

/// Serves the assets and the uploads.
///
/// Uploads of before version 6.1.0 kept any extension: only those of a known
/// type are shown, and browsers download the others.
class _AssetDirectory extends CachingVirtualDirectory {
  /// The directories of our own files, which may be of any type.
  ///
  /// These are listed, rather than that of the uploads, as some file systems
  /// ignore case: there, `/UPLOADS/` is the directory of the uploads too.
  static const assetDirs = {'css', 'fonts', 'img', 'webfonts'};

  _AssetDirectory(super.app, super.fileSystem, {super.source});

  @override
  Future<bool> serveFile(
    File file,
    FileStat stat,
    RequestContext req,
    ResponseContext res,
  ) {
    var directory = p.split(p.relative(file.path, from: source.path)).first;
    if (!assetDirs.contains(directory) &&
        !mediaTypes.containsKey(p.extension(file.path).toLowerCase())) {
      res.headers['content-disposition'] = 'attachment';
    }
    return super.serveFile(file, stat, req, res);
  }
}

AngelConfigurer configureServer(FileSystem fileSystem) {
  return (Angel app) async {
    var executor = app.container.make<QueryExecutor>();
    var webDir = fileSystem.directory('web');
    var uploadsDir = webDir.childDirectory('uploads');
    var hashSecret = _loadHashSecret(app);

    app.get('/', (req, res) async {
      var query = PostQuery()..where!.inReplyTo.equals(-1);
      var posts = await query.get(executor);
      await res.render('index', {'posts': posts.map(_summarize)});
    });

    app.get(
      '/compose',
      chain([
        autoParseQuery(['in_reply_to']),
        validateQuery(
          Validator({
            'in_reply_to': [isInt, isPositive],
          }),
        ),
        (req, res) {
          var params = Map<String, dynamic>.from(req.queryParameters);
          params['title'] = 'Compose';
          return res.render('compose', params);
        },
      ]),
    );

    app.post('/compose', (req, res) async {
      var params = <String, dynamic>{'title': 'Compose'};

      try {
        req.maxBodySize = maxUploadSize;
        var body = await req.parseBody().then((_) => req.bodyAsMap);
        // `autoParse` drops a value that is not a number.
        var replyField = body['in_reply_to']?.toString().trim() ?? '';
        body = autoParse(body, ['in_reply_to']);

        // Keep what was sent in the form, if it is shown again with an error.
        if (body['in_reply_to'] is int) {
          params['in_reply_to'] = body['in_reply_to'];
        }
        params['text'] = body['text']?.toString().replaceAll('\x00', '');

        // Refused, rather than posted as a new thread.
        var replyId = int.tryParse(replyField) ?? 0;
        if (replyField.isNotEmpty && (replyId < 1 || replyId > _maxId)) {
          params.remove('in_reply_to');
          throw FormatException(
            'The post you reply to is not valid. Submit again to start a new '
            'thread instead.',
          );
        }

        var validator = Validator({
          'in_reply_to': [isInt, isPositive],
          'text': isString,
          'user_hash': isString,
        });
        validator.enforce(body);

        // A browser sends a file without a name when none was chosen.
        var uploads = [
          for (var file in req.uploadedFiles ?? <UploadedFile>[])
            if (file.filename?.isNotEmpty ?? false) file,
        ];

        // PostgreSQL cannot store a NUL character in a text.
        if ([
          body['text']?.toString() ?? '',
          for (var file in uploads) file.filename!,
        ].any((text) => text.contains('\x00'))) {
          throw FormatException(
            'The text and the names of files cannot have a NUL character.',
          );
        }

        // Refused before the post is saved, as the column is a varchar(255).
        if (uploads.any((file) => file.filename!.length > 255)) {
          throw FormatException(
            'The name of a file can have 255 characters at most.',
          );
        }

        // If there is no text, there must be at least one file.
        var text = body['text']?.toString().trim() ?? '';
        if (text.isEmpty && uploads.isEmpty) {
          throw FormatException('Either text or uploaded files are required.');
        }

        if (text.length > maxTextLength) {
          throw FormatException(
            'The text can have $maxTextLength characters at most.',
          );
        }

        // If this is a reply, the referenced post must exist. A reply to a
        // comment is one to its thread, whose page shows all of them.
        var inReplyTo = -1;
        var referenceId = replyField.isEmpty ? -1 : replyId;
        // Earlier versions did not check this, so what a comment refers to may
        // not exist, or be a reply to it: then stop at the comment.
        var referenceIds = <int>{};
        while (referenceId > -1 && referenceIds.add(referenceId)) {
          var query = PostQuery()..where!.id.equals(referenceId);
          var reference = await query.getOne(executor);
          if (!reference.isPresent) {
            if (inReplyTo > -1) break;
            params.remove('in_reply_to');
            throw FormatException(
              'The post you reply to does not exist. Submit again to start a '
              'new thread instead.',
            );
          }
          inReplyTo = referenceId;
          referenceId = reference.value.inReplyTo ?? -1;
        }

        // Apply the user's hash identifier, if they have supplied one.
        var userHash = body['user_hash']?.toString().trim();
        if (userHash?.isNotEmpty == true) {
          userHash = hashUser(userHash!, hashSecret);
        } else {
          userHash = null;
        }

        // Save the post and its attachments together, or not at all: the
        // transaction is rolled back if any of it fails.
        Directory? postDir;
        Post post;
        try {
          post = await executor.transaction((tx) async {
            // Create the post.
            var now = DateTime.now();
            var query = PostQuery();
            query.values
              ..inReplyTo = inReplyTo
              ..text = text
              ..userHash = userHash
              ..createdAt = now
              ..updatedAt = now;
            var post = (await query.insert(tx)).value;
            var id = post.id!;
            postDir = uploadsDir.childDirectory(id);

            // Upload the attachments, if any.
            var i = 0;
            for (var attachment in uploads) {
              // Do not trust the extension or the content type that the client
              // sends: a file that is not of a known type is saved as `.bin`,
              // which browsers download rather than open.
              var extension = p.extension(attachment.filename!).toLowerCase();
              var contentType = mediaTypes[extension];
              if (contentType == null) {
                extension = '.bin';
                contentType = 'application/octet-stream';
              }

              var file = postDir!.childFile('$i$extension');
              await file.create(recursive: true);
              await attachment.data.pipe(file.openWrite());

              var now = DateTime.now();
              var query = AttachmentQuery();
              query.values
                ..postId = int.parse(id)
                ..contentTypeString = contentType
                ..filename = attachment.filename
                ..index = i++
                ..path = p.relative(file.path, from: webDir.path)
                ..sizeInBytes = await file.length()
                ..createdAt = now
                ..updatedAt = now;
              await query.insert(tx);
            }

            return post;
          });
        } catch (_) {
          // The files are not part of the transaction.
          if (postDir != null && await postDir!.exists()) {
            await postDir!.delete(recursive: true);
          }
          rethrow;
        }

        // Send the user to either the new thread, or their comment (using URL fragment)
        if (post.inReplyTo == -1) {
          var url = Uri(path: '/post/${post.id}');
          await res.redirect(url);
        } else {
          var url = Uri(
            path: '/post/${post.inReplyTo}',
            fragment: 'comment-${post.id}',
          );
          await res.redirect(url);
        }
      } on AngelHttpException catch (e) {
        if (e.statusCode != 400) rethrow;
        params['error'] = e.errors.firstOrNull ?? e.message;
        res.statusCode = 400;
        return res.render('compose', params);
      } on FormatException catch (e) {
        params['error'] = e.message;
        res.statusCode = 400;
        return res.render('compose', params);
      }
    });

    app.get('/post/int:id', (req, res) async {
      var id = req.params['id'] as int;

      var query = PostQuery()..where!.id.equals(id);
      var optPost = await query.getOne(executor);
      if (!optPost.isPresent) {
        throw AngelHttpException.notFound();
      }

      var post = optPost.value;

      var comments = await _loadReplies(executor, id);

      await res.render('post', {
        'comments': comments,
        'post': post,
        'md': renderMarkdown,
      });
    });

    app.get('/user/:hash', (req, res) async {
      var hash = req.params['hash'] as String;
      // PostgreSQL fails on a NUL character in a text, and no hash has one.
      if (hash.contains('\x00')) throw AngelHttpException.notFound();
      var query = PostQuery()..where!.userHash.equals(hash);
      var posts = await query.get(executor);
      await res.render('index', {
        'posts': posts.map(_summarize),
        'heading': 'User: $hash',
      });
    });

    // Serve the assets
    var vDir = _AssetDirectory(app, fileSystem, source: webDir);
    app.fallback(vDir.handleRequest);

    app.fallback(
      (req, res) => throw AngelHttpException.notFound(
        message: 'The requested path does not exist.',
      ),
    );

    var oldErrorHandler = app.errorHandler;
    app.errorHandler = (e, req, res) async {
      if (!req.accepts('text/html', strict: true)) {
        return await oldErrorHandler(e, req, res);
      } else {
        return await res.render('error', {'message': e.message});
      }
    };
  };
}
