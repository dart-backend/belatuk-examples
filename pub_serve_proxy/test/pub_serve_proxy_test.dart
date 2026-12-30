import 'dart:io';

import 'package:angel3_framework/angel3_framework.dart';
import 'package:angel3_framework/http.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:test/test.dart';

import '../bin/main.dart' as example;

/// Connects to a server of the tests in place of `localhost:8080`, which may
/// be in use.
base class _DevServerOverrides extends IOOverrides {
  final int devServerPort;

  _DevServerOverrides(this.devServerPort);

  @override
  Future<ConnectionTask<Socket>> socketStartConnect(
    host,
    int port, {
    sourceAddress,
    int sourcePort = 0,
  }) => super.socketStartConnect(
    port == 8080 ? InternetAddress.loopbackIPv4 : host,
    port == 8080 ? devServerPort : port,
    sourceAddress: sourceAddress,
    sourcePort: sourcePort,
  );
}

void main() {
  var packageDir = Directory.current;
  late Directory dir;
  late HttpServer devServer;
  late AngelHttp server;
  late Uri url;

  setUp(() async {
    // In place of `build_runner serve`.
    devServer = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    devServer.listen((request) async {
      if (WebSocketTransformer.isUpgradeRequest(request)) {
        var socket = await WebSocketTransformer.upgrade(request);
        socket.listen((message) => socket.add('echo $message'));
        return;
      }
      if (request.uri.path == '/missing') request.response.statusCode = 404;
      request.response.write('dev ${request.method} ${request.uri}');
      await request.response.close();
    });
    IOOverrides.global = _DevServerOverrides(devServer.port);

    // The files of `build/web` are of the current directory.
    dir = await Directory.systemTemp.createTemp('pub_serve_proxy_test');
    await Directory('${dir.path}/build/web').create(recursive: true);
    await File('${dir.path}/build/web/main.js').writeAsString('built');
    Directory.current = dir;
  });

  tearDown(() async {
    await server.close();
    await devServer.close(force: true);
    IOOverrides.global = null;
    Directory.current = packageDir;
    await dir.delete(recursive: true);
  });

  Future<void> start(String environment) async {
    var app = Angel(
      environment: AngelEnvironment(environment),
      logger: Logger.detached('pub_serve_proxy_test'),
    );
    await app.configure(example.configureServer);
    server = AngelHttp(app);
    await server.startServer('127.0.0.1', 0);
    url = server.uri;
  }

  group('in development', () {
    setUp(() => start('development'));

    test('requests are sent to the development server', () async {
      var response = await http.get(url.resolve('/main.js'));
      expect(response.body, 'dev GET /main.js');
      expect(
        (await http.post(url.resolve('/form'), body: 'text')).body,
        'dev POST /form',
      );
    });

    test('the query of a request is sent too', () async {
      var response = await http.get(url.resolve('/main.js?a=b'));
      expect(response.body, 'dev GET /main.js?a=b');
    }, skip: '`angel3_proxy` 10.1.1 leaves out the query.');

    test('its 404 is that of the development server', () async {
      var response = await http.get(url.resolve('/missing'));
      expect(response.statusCode, 404);
      expect(response.body, 'dev GET /missing');
    });

    test('WebSockets are proxied too', () async {
      var socket = await WebSocket.connect(
        '${url.replace(scheme: 'ws', path: '/socket')}',
      );
      socket.add('hi');
      expect(await socket.first, 'echo hi');
      await socket.close();
    });

    test('a development server that is not running is an error', () async {
      await devServer.close(force: true);
      var response = await http.get(url.resolve('/main.js'));
      expect(response.statusCode, greaterThanOrEqualTo(500));
    });
  });

  group('in production', () {
    setUp(() => start('production'));

    test('the built files are served', () async {
      expect((await http.get(url.resolve('/main.js'))).body, 'built');
    });

    test('another file is a 404, and is not proxied', () async {
      var response = await http.get(url.resolve('/other.js'));
      expect(response.statusCode, 404);
      expect(response.body, isNot(contains('dev GET')));
    });
  });
}
