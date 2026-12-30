import 'dart:io';

import 'package:angel3_framework/angel3_framework.dart';
import 'package:angel3_framework/http.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:logging/logging.dart';
import 'package:test/test.dart';
import 'package:yewtube/yewtube.dart';

void main() {
  var packageDir = Directory.current;
  late Directory dir;
  late AngelHttp server;
  late Uri url;

  setUp(() async {
    // The app reads and writes files of the current directory: run it in
    // another, to keep the videos of the example.
    dir = await Directory.systemTemp.createTemp('yewtube_test');
    for (var name in ['config', 'views']) {
      await Directory('${dir.path}/$name').create();
      for (var file in Directory(name).listSync().whereType<File>()) {
        await file.copy('${dir.path}/$name/${file.uri.pathSegments.last}');
      }
    }
    Directory.current = dir;
    await Directory('web/uploads').create(recursive: true);
    await File('db.json').writeAsString('[]');

    var app = Angel(logger: Logger.detached('yewtube_test'));
    await app.configure(configureServer);
    server = AngelHttp(app);
    await server.startServer('127.0.0.1', 0);
    url = server.uri;
  });

  tearDown(() async {
    await server.close();
    Directory.current = packageDir;
    await dir.delete(recursive: true);
  });

  Future<int> upload(String type, {int size = 10}) async {
    var request = http.MultipartRequest('POST', url.resolve('/upload'))
      ..followRedirects = false
      ..fields.addAll({'title': 'Title', 'description': 'Description'})
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          List.filled(size, 0),
          filename: 'video',
          contentType: MediaType.parse(type),
        ),
      );
    var response = await request.send();
    await response.stream.drain<void>();
    return response.statusCode;
  }

  List<String> uploads() => [
    for (var file in Directory('web/uploads').listSync())
      file.uri.pathSegments.last,
  ];

  for (var MapEntry(key: type, value: extension) in videoExtensions.entries) {
    test('$type is saved as $extension', () async {
      expect(await upload(type), 302);
      expect(uploads().single, endsWith(extension));
    });
  }

  for (var type in ['video/html', 'video/svg+xml', 'text/html']) {
    test('$type is refused', () async {
      expect(await upload(type), 400);
      expect(uploads(), isEmpty);
    });
  }

  test('a video can be larger than 10 MB', () async {
    expect(await upload('video/mp4', size: 11 * 1024 * 1024), 302);
  });

  test('the home page shows the videos', () async {
    await upload('video/mp4');
    var name = uploads().single;
    expect((await http.get(url)).body, contains('&#47;uploads&#47;$name'));
    var response = await http.get(url.resolve('/uploads/$name'));
    expect(response.headers['content-type'], 'video/mp4');
    expect(response.headers, isNot(contains('content-disposition')));
  });

  test('an upload that fails leaves no file', () async {
    // The video cannot be added to a database that is not JSON.
    await File('db.json').writeAsString('not JSON');
    expect(await upload('video/mp4'), 500);
    expect(uploads(), isEmpty);
  });

  test('a file that is not a video is downloaded', () async {
    await File('web/uploads/old.html').writeAsString('<script></script>');
    var response = await http.get(url.resolve('/uploads/old.html'));
    expect(response.statusCode, 200);
    expect(response.headers['content-disposition'], 'attachment');
  });
}
