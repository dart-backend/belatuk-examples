import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../bin/main.dart' as example;
import 'run_example.dart';

const demo = {'name': 'demo', 'avatar_bytes': 'aGk='};
const other = {'name': 'other', 'avatar_bytes': 'aGk='};

/// A client of the chat, whose events are read in turn.
class Client {
  final WebSocket _socket;
  final StreamIterator<dynamic> _events;

  Client._(this._socket) : _events = StreamIterator(_socket);

  static Future<Client> connect(Uri url) async =>
      Client._(await WebSocket.connect('$url'));

  void send(String eventName, Object? data) =>
      _socket.add(json.encode({'eventName': eventName, 'data': data}));

  /// The data of the next event, which must be of [eventName].
  Future<dynamic> next(String eventName) async {
    var hasEvent = await _events.moveNext().timeout(const Duration(seconds: 5));
    expect(hasEvent, isTrue, reason: 'The server closed the connection.');
    var event = json.decode(_events.current as String) as Map;
    expect(event['eventName'], eventName);
    return event['data'];
  }

  Future<void> signIn(Map user) async {
    send('sign_in', user);
    expect(await next('signed_in'), user);
    expect(await next('user_joined'), user);
  }

  Future<void> close() => _socket.close();
}

void main() {
  late Uri url;
  late Client client;

  setUpAll(() async {
    var server = await runExample(example.main);
    url = server.replace(scheme: 'ws', path: '/ws');
  });

  setUp(() async => client = await Client.connect(url));
  tearDown(() => client.close());

  test('users see who joins, writes and leaves', () async {
    await client.signIn(demo);

    var second = await Client.connect(url);
    await second.signIn(other);
    expect(await client.next('user_joined'), other);

    second.send('message', {'text': 'hi', 'user': other});
    expect((await client.next('message'))['text'], 'hi');

    await second.close();
    expect(await client.next('user_left'), other);
  });

  test('a message is of the user who signed in', () async {
    await client.signIn(demo);
    client.send('message', {'text': 'hi', 'user': other});
    expect((await client.next('message'))['user'], demo);
  });

  test('a message can have an image', () async {
    await client.signIn(demo);
    client.send('message', {'text': '', 'user': demo, 'image_bytes': 'aGk='});
    expect((await client.next('message'))['image_bytes'], 'aGk=');
  });

  test('a guest cannot write', () async {
    client.send('message', {'text': 'hi', 'user': demo});
    // The next event is that of signing in, not the message.
    await client.signIn(demo);
  });

  // Each is answered with an error, and leaves the server running.
  for (var data in [
    null,
    {'name': 'demo'},
    {'name': 5, 'avatar_bytes': 'aGk='},
    {'name': 'demo', 'avatar_bytes': 5},
    {'name': 'demo', 'avatar_bytes': '%%'},
    {
      'name': 'demo',
      'avatar_bytes': [1, 2],
    },
  ]) {
    test('signing in with ${json.encode(data)} is an error', () async {
      client.send('sign_in', data);
      expect((await client.next('error'))['status_code'], 400);
      await client.signIn(demo);
    });
  }

  for (var data in [
    {'text': 'hi'},
    {'text': 5, 'user': demo},
    {'text': 'hi', 'user': 'demo'},
    {'text': 'hi', 'user': demo, 'timestamp': 'now'},
    {'text': 'hi', 'user': demo, 'image_bytes': 5},
  ]) {
    test('the message ${json.encode(data)} is an error', () async {
      await client.signIn(demo);
      client.send('message', data);
      expect((await client.next('error'))['status_code'], 400);
      client.send('message', {'text': 'still here', 'user': demo});
      expect((await client.next('message'))['text'], 'still here');
    });
  }
}
