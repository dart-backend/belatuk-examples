import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import '../bin/main.dart' as example;
import 'run_example.dart';

void main() {
  late Uri url;

  setUpAll(() async => url = await runExample(example.main));

  test('/ says hello', () async {
    expect((await http.get(url)).body, 'Hello, world!');
  });

  test('/headers shows the headers of the request', () async {
    var response = await http.get(
      url.resolve('/headers'),
      headers: {'x-test': 'value'},
    );
    expect(response.body, contains('x-test=[value]'));
  });

  group('/greet', () {
    test('greets a name', () async {
      var response = await http.post(
        url.resolve('/greet'),
        body: {'name': 'Angel'},
      );
      expect(response.body, 'Hello, Angel!');
    });

    test('needs a name', () async {
      var response = await http.post(url.resolve('/greet'), body: {'a': 'b'});
      expect(response.statusCode, 400);
      expect(response.body, 'Oops! You forgot to include your name.');
    });
  });

  test('another page is a 404', () async {
    expect((await http.get(url.resolve('/other'))).statusCode, 404);
  });
}
