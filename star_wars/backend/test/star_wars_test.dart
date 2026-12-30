import 'dart:convert';

import 'package:angel3_framework/angel3_framework.dart';
import 'package:angel3_framework/http.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:star_wars/star_wars.dart';
import 'package:test/test.dart';

void main() {
  late AngelHttp server;
  late Uri url;

  Future<void> start(String environment) async {
    var app = Angel(
      environment: AngelEnvironment(environment),
      logger: Logger.detached('star_wars_test'),
    );
    await app.configure(configureServer);
    server = AngelHttp(app);
    await server.startServer('127.0.0.1', 0);
    url = server.uri;
  }

  tearDown(() => server.close());

  Future<http.Response> post(String path, Object body) => http.post(
    url.resolve(path),
    headers: {'content-type': 'application/json'},
    body: json.encode(body),
  );

  /// The types of the heroes of many queries, as each picks one at random.
  Future<Set<String>> heroTypes([String args = '']) async {
    var types = <String>{};
    for (var i = 0; i < 100; i++) {
      var response = await post('/graphql', {
        'query': '{ hero$args { __typename } }',
      });
      var result = json.decode(response.body) as Map;
      expect(result, isNot(contains('errors')));
      types.add(result['data']['hero']['__typename'] as String);
    }
    return types;
  }

  test('a hero is a droid or a human', () async {
    await start('production');
    await post('/api/droids', {'name': 'R2-D2'});
    expect(await heroTypes(), {'Droid', 'Human'});
    // An episode of null is as none.
    expect(await heroTypes('(ep: null)'), {'Droid', 'Human'});
  });

  test('a hero of an episode appears in it', () async {
    await start('production');
    // Neither appears in an episode, and neither may break the query.
    await post('/api/droids', {'name': 'R2-D2'});
    await post('/api/droids', {'name': 'C-3PO', 'appears_in': 'JEDI'});
    expect(await heroTypes('(ep: JEDI)'), {'Human'});
    await post('/api/droids', {
      'name': 'BB-8',
      'appears_in': ['JEDI'],
    });
    expect(await heroTypes('(ep: JEDI)'), {'Droid', 'Human'});
  });

  for (var (environment, isServed) in [
    ('development', true),
    ('production', false),
  ]) {
    test(
      'GraphiQL is ${isServed ? '' : 'not '}served in $environment',
      () async {
        await start(environment);
        var home = await http.get(url);
        expect(home.body.contains('graphiql"'), isServed);
        var graphiql = await http.get(url.resolve('/graphiql'));
        expect(graphiql.statusCode, isServed ? 200 : 404);
      },
    );
  }
}
