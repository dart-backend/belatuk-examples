import 'dart:convert';
import 'dart:io';

import 'package:angel3_framework/angel3_framework.dart';
import 'package:angel3_framework/http.dart';
import 'package:angel3_jael/angel3_jael.dart';
import 'package:angel3_orm/angel3_orm.dart';
import 'package:dchan/src/config/members.dart';
import 'package:dchan/src/routes/routes.dart';
import 'package:file/local.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:test/test.dart';

import 'memory_executor.dart';

void main() {
  const fs = LocalFileSystem();
  var packageDir = Directory.current;
  late Directory dir;
  late MemoryExecutor executor;
  late AngelHttp server;
  late Uri url;

  setUp(() async {
    // The board writes to `web/uploads` of the current directory: run it in
    // another, to keep the uploads of the example.
    dir = await Directory.systemTemp.createTemp('dchan_test');
    Directory.current = dir;
    await Directory('web/uploads').create(recursive: true);

    executor = MemoryExecutor();
    var app = Angel(logger: Logger.detached('dchan_test'))
      ..configuration['user_hash_secret'] = 'secret'
      ..container.registerSingleton<QueryExecutor>(executor);
    await app.configure(
      jael(
        fs.directory(packageDir.uri.resolve('views').toFilePath()),
        memberResolver: readModelMember,
      ),
    );
    await app.configure(configureServer(fs));
    server = AngelHttp(app);
    await server.startServer('127.0.0.1', 0);
    url = server.uri;
  });

  tearDown(() async {
    await server.close();
    Directory.current = packageDir;
    await dir.delete(recursive: true);
  });

  /// Submits the form, with [files] of their content by name.
  Future<http.Response> post(
    Map<String, String> fields, [
    Map<String, String> files = const {},
  ]) async {
    var request = http.MultipartRequest('POST', url.resolve('/compose'))
      ..followRedirects = false
      ..headers['accept'] = 'text/html'
      ..fields.addAll(fields);
    files.forEach((name, content) {
      request.files.add(
        http.MultipartFile.fromString('attachments', content, filename: name),
      );
    });
    return http.Response.fromStream(await request.send());
  }

  Future<http.Response> get(String path) => http.get(url.resolve(path));

  group('posts', () {
    test('are shown, with their HTML as text', () async {
      var response = await post({'text': 'A vector<int> of <b>numbers</b>'});
      expect(response.statusCode, 302);
      expect(response.headers['location'], endsWith('/post/1'));
      expect(
        (await get('/post/1')).body,
        contains('A vector&lt;int&gt; of &lt;b&gt;numbers&lt;/b&gt;'),
      );
    });

    test('need text or a file', () async {
      // As a browser sends a form in which no file was chosen.
      var response = await post({'text': ''}, {'': ''});
      expect(response.statusCode, 400);
      expect(executor.posts, isEmpty);
    });

    test('of text only have no attachment', () async {
      expect((await post({'text': 'hi'}, {'': ''})).statusCode, 302);
      expect(executor.attachments, isEmpty);
    });

    test('have a limited length', () async {
      expect((await post({'text': 'a' * maxTextLength})).statusCode, 302);
      expect((await post({'text': 'a' * (maxTextLength + 1)})).statusCode, 400);
      expect(executor.posts, hasLength(1));
    });

    test('are shortened in the index', () async {
      await post({'text': '😀' * (excerptLength + 50)});
      var body = (await get('/')).body;
      expect('😀'.allMatches(body), hasLength(excerptLength));
      expect(body, contains('&#47;post&#47;1'));
    });

    test('of the length of an excerpt are shown as they are', () async {
      await post({'text': '😀' * excerptLength});
      var body = (await get('/')).body;
      expect('😀'.allMatches(body), hasLength(excerptLength));
      expect(body, isNot(contains('…')));
    });

    test('cannot have a NUL character', () async {
      expect((await post({'text': 'a\x00b'})).statusCode, 400);
      expect(
        (await post({'text': 'a'}, {'a\x00.png': 'image'})).statusCode,
        400,
      );
      expect(executor.posts, isEmpty);
    });

    test('show a keyed hash of the user', () async {
      await post({'text': 'hi', 'user_hash': 'sunshine'});
      var hash = hashUser('sunshine', 'secret');
      expect(hash, isNot(hashUser('sunshine', 'other')));
      expect((await get('/post/1')).body, contains(hash));
      expect((await get('/user/$hash')).body, contains('hi'));
    });

    test('of a user whose hash has a NUL character are a 404', () async {
      expect((await get('/user/a%00b')).statusCode, 404);
    });

    test('that cannot be read are a 400', () async {
      var response = await http.post(
        url.resolve('/compose'),
        headers: {'content-type': 'multipart/form-data; boundary=B'},
        body: '--B\r\nContent-Disposition: form-data; name="text"\r\n\r\nhel',
      );
      expect(response.statusCode, 400);
    });
  });

  group('replies', () {
    test('to a comment are added to its thread', () async {
      await post({'text': 'thread'});
      await post({'text': 'comment', 'in_reply_to': '1'});
      var response = await post({'text': 'nested', 'in_reply_to': '2'});
      expect(response.headers['location'], endsWith('/post/1#comment-3'));
      expect((await get('/post/1')).body, contains('nested'));
    });

    test('that are refused keep the thread', () async {
      await post({'text': 'thread'});
      var response = await post({'text': '', 'in_reply_to': '1'});
      expect(response.statusCode, 400);
      expect(
        response.body,
        contains('name="in_reply_to" type="hidden" value="1"'),
      );
    });

    for (var id in ['999', '12abc', '0', '-5', '99999999999']) {
      test('to post $id are refused, and keep their text', () async {
        var response = await post({'text': 'my text', 'in_reply_to': id});
        expect(response.statusCode, 400);
        expect(response.body, contains('my text</textarea>'));
        // So that it can be submitted again, as a new thread.
        expect(response.body, isNot(contains('name="in_reply_to"')));
        expect(executor.posts, isEmpty);
      });
    }
  });

  group('replies of before version 6.1.0', () {
    test('to a comment are shown in its thread, and on its page', () async {
      executor
        ..addOldPost('thread')
        ..addOldPost('comment', inReplyTo: 1)
        ..addOldPost('nested', inReplyTo: 2)
        ..addOldPost('last', inReplyTo: 1);
      List<String?> ids(String body) => [
        for (var match in RegExp('id="comment-(\\d+)"').allMatches(body))
          match[1],
      ];
      expect(ids((await get('/post/1')).body), ['1', '2', '3', '4']);
      expect(ids((await get('/post/2')).body), ['2', '3']);
    });

    test('to each other can be read and replied to', () async {
      executor
        ..addOldPost('first', inReplyTo: 2)
        ..addOldPost('second', inReplyTo: 1);
      expect((await get('/post/1')).body, contains('second'));
      var response = await post({'text': 'new', 'in_reply_to': '1'});
      expect(response.statusCode, 302);
      expect((await get('/post/1')).body, contains('new'));
    });

    test('to a post that does not exist can be replied to', () async {
      executor.addOldPost('orphan', inReplyTo: 999);
      var response = await post({'text': 'new', 'in_reply_to': '1'});
      expect(response.headers['location'], endsWith('/post/1#comment-2'));
    });
  });

  group('uploads', () {
    test('of images are shown', () async {
      await post({'text': 'hi'}, {'a.PNG': 'image'});
      expect(
        (await get('/post/1')).body,
        contains(
          '<img style="max-height: 5em" src="&#47;uploads&#47;1&#47;0.png">',
        ),
      );
      var response = await get('/uploads/1/0.png');
      expect(response.body, 'image');
      expect(response.headers, isNot(contains('content-disposition')));
    });

    for (var name in ['a.html', 'a.svg', 'a']) {
      test('of $name can only be downloaded', () async {
        await post({'text': 'hi'}, {name: '<script></script>'});
        expect((await get('/post/1')).body, contains('download="$name"'));
        var response = await get('/uploads/1/0.bin');
        expect(response.headers['content-type'], 'application/octet-stream');
        expect(response.headers['content-disposition'], 'attachment');
      });
    }

    test('of before version 6.1.0 are downloaded', () async {
      await File('web/uploads/old.html').writeAsString('<script></script>');
      var response = await get('/uploads/old.html');
      expect(response.statusCode, 200);
      expect(response.headers['content-disposition'], 'attachment');
    });

    test('that fail leave neither a post nor files', () async {
      var response = await post(
        {'text': 'hi'},
        {'a.png': 'image', MemoryExecutor.failingFilename: 'image'},
      );
      expect(response.statusCode, 500);
      expect(executor.posts, isEmpty);
      expect(executor.attachments, isEmpty);
      expect(Directory('web/uploads').listSync(), isEmpty);
    });

    test('with a long name are refused', () async {
      var response = await post({'text': 'hi'}, {'${'a' * 300}.png': 'image'});
      expect(response.statusCode, 400);
      expect(executor.posts, isEmpty);
    });
  });

  group('Markdown', () {
    test('is rendered', () {
      expect(renderMarkdown('**a** `b<c>`'), contains('<strong>a</strong>'));
      expect(renderMarkdown('`b<c>`'), contains('<code>b&lt;c&gt;</code>'));
      expect(renderMarkdown('a[^1]\n\n[^1]: note'), contains('note'));
    });

    for (var text in [
      '<script>alert(1)</script>',
      'a\n<img src=x onerror=alert(1)>',
      '[a](javascript:alert(1))',
      '![a](javascript:alert(1))',
      '<javascript:alert(1)>',
    ]) {
      test('runs no script of ${json.encode(text)}', () {
        var html = renderMarkdown(text);
        expect(
          html,
          isNot(matches(RegExp('<script|<[^>]*(onerror|javascript:)'))),
        );
      });
    }
  });

  for (var command in ['refresh', 'reset', 'rollback']) {
    test('the migration "$command" needs ANGEL_ENV', () async {
      var result = await Process.run(
        Platform.resolvedExecutable,
        ['bin/migrate.dart', command],
        workingDirectory: packageDir.path,
        includeParentEnvironment: false,
        environment: {
          for (var name in ['HOME', 'PATH', 'SystemRoot', 'LOCALAPPDATA'])
            name: ?Platform.environment[name],
          // Never a real database, should the command run after all.
          'DCHAN_DB_HOST': 'db.invalid',
        },
      );
      expect(result.exitCode, 64);
      expect(result.stderr, contains('ANGEL_ENV'));
    });
  }
}
