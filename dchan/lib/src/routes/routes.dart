import 'dart:convert';

import 'package:angel3_framework/angel3_framework.dart';
import 'package:angel3_orm/angel3_orm.dart';
import 'package:angel3_static/angel3_static.dart';
import 'package:angel3_validate/server.dart';
import 'package:convert/convert.dart';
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

/// Renders the Markdown of a post to HTML that is safe to show.
///
/// Markdown may hold any HTML, scripts too, and anyone can post: always
/// sanitize it before printing it unescaped, as `views/post.jael` does.
String renderMarkdown(String text) => sanitizeHtml(
  markdown.markdownToHtml(text, extensionSet: markdown.ExtensionSet.gitHubWeb),
);

/// Serves the assets and the uploads.
///
/// Uploads of before version 6.1.0 kept any extension: only those of a known
/// type are shown, and browsers download the others.
class _AssetDirectory extends CachingVirtualDirectory {
  final Directory uploadsDir;

  _AssetDirectory(super.app, super.fileSystem, this.uploadsDir, {super.source});

  @override
  Future<bool> serveFile(
    File file,
    FileStat stat,
    RequestContext req,
    ResponseContext res,
  ) {
    if (p.isWithin(uploadsDir.path, file.path) &&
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

    app.get('/', (req, res) async {
      var query = PostQuery()..where!.inReplyTo.equals(-1);
      var posts = await query.get(executor).then((posts) {
        return posts.map((p) {
          // If there is no text, add some filler text, ex. [image.jpg], [2.png]
          if (p.text!.isEmpty) {
            return p.copyWith(
              text:
                  '${p.attachments.length} File(s) - [${p.attachments.map((a) => a.filename).join(', ')}]',
            );
          } else {
            return p;
          }
        });
      });
      print(posts);
      await res.render('index', {'posts': posts});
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
          params
            ..['title'] = 'Compose'
            ..['meta'] = json.encode(req.queryParameters);
          return res.render('compose', params);
        },
      ]),
    );

    app.post('/compose', (req, res) async {
      var params = <String, dynamic>{'title': 'Compose'};

      try {
        var body = await req.parseBody().then((_) => req.bodyAsMap);
        body = autoParse(body, ['in_reply_to']);
        var validator = Validator({
          'meta': isString,
          'in_reply_to': [isInt, isPositive],
          'text': isString,
          'user_hash': isString,
        });
        validator.enforce(body);

        // Try to persist data sent to the client.
        try {
          params.addAll(
            ((json.decode(body['meta'] as String? ?? '{}'))
                  as Map<String, dynamic>)
              ..remove('title'),
          );
        } catch (_) {}

        // A browser sends a file without a name when none was chosen.
        var uploads = [
          for (var file in req.uploadedFiles ?? <UploadedFile>[])
            if (file.filename?.isNotEmpty ?? false) file,
        ];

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

        // If this is a reply, the referenced post must exist.
        var inReplyTo = int.tryParse(body['in_reply_to']?.toString() ?? '-1')!;
        if (inReplyTo > -1) {
          //var query = PostQuery()..where!.id.equals(inReplyTo);
          //var reference = await query.get(executor!);

          //if (reference == null) {
          //  params.remove('in_reply_to');
          //  throw FormatException(
          //      'The referenced post does not exist. Creating a new thread instead.');
          //}
        }

        // Apply the user's hash identifier, if they have supplied one.
        var userHash = body['user_hash']?.toString().trim();
        if (userHash?.isNotEmpty == true) {
          var hashBytes = sha256.convert(utf8.encode(userHash!)).bytes;
          userHash = hex.encode(hashBytes);
        } else {
          userHash = null;
        }

        // Create the post.
        var now = DateTime.now();
        var query = PostQuery();
        query.values
          ..inReplyTo = inReplyTo
          ..text = text
          ..userHash = userHash
          ..createdAt = now
          ..updatedAt = now;
        var post = await query.insert(executor);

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

          var file = uploadsDir
              .childDirectory(post.value.id!)
              .childFile('$i$extension');
          await file.create(recursive: true);
          await attachment.data.pipe(file.openWrite());

          var now = DateTime.now();
          var query = AttachmentQuery();
          query.values
            ..postId = int.parse(post.value.id!)
            ..contentTypeString = contentType
            ..filename = attachment.filename
            ..index = i++
            ..path = p.relative(file.path, from: webDir.path)
            ..sizeInBytes = await file.length()
            ..createdAt = now
            ..updatedAt = now;
          await query.insert(executor);
        }

        // Send the user to either the new thread, or their comment (using URL fragment)
        if (post.value.inReplyTo == -1) {
          var url = Uri(path: '/post/${post.value.id}');
          await res.redirect(url);
        } else {
          var url = Uri(
            path: '/post/${post.value.inReplyTo}',
            fragment: 'comment-${post.value.id}',
          );
          await res.redirect(url);
        }
      } on AngelHttpException catch (e) {
        if (e.statusCode != 400) rethrow;
        params['error'] = e.errors.first;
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

      List<Post> comments;
      if (post.inReplyTo != -1) {
        comments = [];
      } else {
        var query = PostQuery()..where!.inReplyTo.equals(int.parse(post.id!));
        comments = await query.get(executor);
      }

      await res.render('post', {
        'comments': comments,
        'post': post,
        'md': renderMarkdown,
      });
    });

    app.get('/user/:hash', (req, res) async {
      var hash = req.params['hash'] as String;
      var query = PostQuery()..where!.userHash.equals(hash);
      var posts = await query.get(executor).then((posts) {
        return posts.map((p) {
          // If there is no text, add some filler text, ex. [image.jpg], [2.png]
          if (p.text!.isEmpty) {
            return p.copyWith(
              text:
                  '${p.attachments.length} File(s) - [${p.attachments.map((a) => a.filename).join(', ')}]',
            );
          } else {
            return p;
          }
        });
      });
      await res.render('index', {'posts': posts, 'heading': 'User: $hash'});
    });

    // Serve the assets
    var vDir = _AssetDirectory(app, fileSystem, uploadsDir, source: webDir);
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
