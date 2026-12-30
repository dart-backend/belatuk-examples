import 'dart:async';
import 'dart:io';

/// Runs the `main` of an example, whose server listens on a port of its own
/// rather than on its fixed one, which may be in use. Returns its address.
Future<Uri> runExample(void Function() main) async {
  var overrides = _FreePort();
  runZoned(
    () => IOOverrides.runWithIOOverrides(main, overrides),
    // Keep the log of the server out of the results of the tests.
    zoneSpecification: ZoneSpecification(print: (_, _, _, _) {}),
  );
  // `main` does not return a `Future`, so wait for its server instead.
  var port = await overrides.port.future;
  return Uri(scheme: 'http', host: '127.0.0.1', port: port);
}

base class _FreePort extends IOOverrides {
  final port = Completer<int>();

  @override
  Future<ServerSocket> serverSocketBind(
    address,
    int port, {
    int backlog = 0,
    bool v6Only = false,
    bool shared = false,
  }) async {
    var socket = await super.serverSocketBind(
      InternetAddress.loopbackIPv4,
      0,
      backlog: backlog,
      v6Only: v6Only,
      shared: shared,
    );
    this.port.complete(socket.port);
    return socket;
  }
}
