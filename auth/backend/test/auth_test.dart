import 'dart:convert';

import 'package:auth/auth.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import '../bin/main.dart' as example;
import 'run_example.dart';

void main() {
  late Uri url;

  setUpAll(() async => url = await runExample(example.main));

  /// Sends a request as a browser does, but without following redirects.
  Future<http.Response> send(
    String method,
    String path, {
    String? cookie,
    Map<String, String>? form,
    String accept = 'text/html',
  }) async {
    var request = http.Request(method, url.resolve(path))
      ..followRedirects = false
      ..headers['accept'] = accept;
    if (cookie != null) request.headers['cookie'] = cookie;
    if (form != null) request.bodyFields = form;
    return http.Response.fromStream(await request.send());
  }

  Future<http.Response> logIn(String username, String password) => send(
    'POST',
    '/login',
    form: {'username': username, 'password': password},
  );

  /// The `token` cookie of a log in, as a browser sends it back.
  Future<String> logInCookie() async {
    var response = await logIn('demo', 'demo123');
    return response.headers['set-cookie']!.split(';').first;
  }

  group('a guest', () {
    test('sees the home page and the form', () async {
      expect((await send('GET', '/')).statusCode, 200);
      var form = await send('GET', '/login.html');
      expect(form.statusCode, 200);
      expect(form.body, contains('action="/login"'));
    });

    for (var method in ['GET', 'HEAD', 'POST']) {
      test('cannot $method the protected page', () async {
        var browser = await send(method, '/secret.html');
        expect(browser.statusCode, 302);
        expect(browser.headers['location'], endsWith('/login.html'));

        var client = await send(
          method,
          '/secret.html',
          accept: 'application/json',
        );
        expect(client.statusCode, 401);
        expect(client.body, isNot(contains('You made it')));
      });
    }

    test('cannot read the protected page as a static file', () async {
      for (var path in [
        '/protected/secret.html',
        '/..%2fprotected/secret.html',
        '/secret.html/',
      ]) {
        var response = await send('GET', path);
        expect(response.body, isNot(contains('You made it')), reason: path);
      }
    });
  });

  group('a log in', () {
    test('gives a cookie that opens the protected page', () async {
      var response = await logIn('demo', 'demo123');
      expect(response.statusCode, 302);
      expect(response.headers['location'], endsWith('/secret.html'));
      expect(response.headers['set-cookie'], startsWith('token='));
      expect(response.headers['set-cookie'], contains('HttpOnly'));

      var page = await send(
        'GET',
        '/secret.html',
        cookie: response.headers['set-cookie']!.split(';').first,
      );
      expect(page.statusCode, 200);
      expect(page.body, contains('You made it'));
      expect(page.headers['cache-control'], contains('no-store'));
    });

    test('holds the username, but not the password', () async {
      var payload = Uri.decodeComponent(await logInCookie()).split('.')[1];
      var text = utf8.decode(base64Url.decode(base64Url.normalize(payload)));
      expect(text, contains('demo'));
      expect(text, isNot(contains('demo123')));
      expect(text, isNot(contains(r'$2')));
    });

    for (var (username, password) in [
      ('demo', 'wrong'),
      ('demo', ''),
      ('nobody', 'demo123'),
      ('nobody', 'no user'),
    ]) {
      test('as "$username" with "$password" is refused', () async {
        var response = await logIn(username, password);
        expect(response.headers['location'], isNot(endsWith('/secret.html')));
        expect(
          response.headers['set-cookie'] ?? '',
          isNot(contains('token=ey')),
        );
      });
    }

    test('sends a user who has logged in home from the form', () async {
      var response = await send(
        'GET',
        '/login.html',
        cookie: await logInCookie(),
      );
      expect(response.statusCode, 302);
      expect(Uri.parse(response.headers['location']!).path, '/');
    });
  });

  test('a changed JWT is refused', () async {
    var parts = (await logInCookie()).split('.');
    var payload = json.decode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    // Sign in as someone else, with the signature of the demo user.
    var forged = json.encode(payload).replaceAll('demo', 'admin');
    parts[1] = base64Url.encode(utf8.encode(forged)).replaceAll('=', '');
    var response = await send('GET', '/secret.html', cookie: parts.join('.'));
    expect(response.statusCode, 302);
    expect(response.headers['location'], endsWith('/login.html'));
  });

  test('a log out removes the cookie', () async {
    var response = await send('POST', '/logout', cookie: await logInCookie());
    expect(response.statusCode, 302);
    var cookie = response.headers['set-cookie']!;
    expect(cookie, startsWith('token='));
    expect(cookie, isNot(startsWith('token=ey')));
  });

  test('a password is checked against that of its user', () {
    var user = User('name', 'password');
    expect(User.checkPassword(user, 'password'), isTrue);
    expect(User.checkPassword(user, 'other'), isFalse);
    expect(User.checkPassword(null, 'password'), isFalse);
    // The text of the hash that is checked when there is no user.
    expect(User.checkPassword(null, 'no user'), isFalse);
  });
}
