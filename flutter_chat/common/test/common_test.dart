import 'dart:convert';
import 'dart:typed_data';

import 'package:common/common.dart';
import 'package:test/test.dart';

void main() {
  var user = User(name: 'demo', avatarBytes: Uint8List.fromList([1, 2, 3]));

  /// Sends [map] as the app and the server do, as JSON.
  Map send(Map map) => json.decode(json.encode(map)) as Map;

  test('a user is the same after it is sent', () {
    var map = send(UserSerializer.toMap(user));
    expect(map, {'name': 'demo', 'avatar_bytes': 'AQID'});
    expect(UserSerializer.fromMap(map), user);
  });

  test('a message is the same after it is sent', () {
    var message = Message(
      user: user,
      text: 'hi',
      imageBytes: Uint8List.fromList([4, 5]),
      timestamp: DateTime.utc(2027),
    );
    expect(
      MessageSerializer.fromMap(send(MessageSerializer.toMap(message))),
      message,
    );
  });

  test('a message only needs a user', () {
    var message = MessageSerializer.fromMap({
      'user': UserSerializer.toMap(user),
    });
    expect(message.user, user);
    expect(message.text, isNull);
    expect(message.imageBytes, isNull);
    expect(() => MessageSerializer.fromMap({}), throwsFormatException);
  });

  for (var field in ['name', 'avatar_bytes']) {
    test('a user needs $field', () {
      var map = UserSerializer.toMap(user)..remove(field);
      expect(() => UserSerializer.fromMap(map), throwsFormatException);
    });
  }
}
