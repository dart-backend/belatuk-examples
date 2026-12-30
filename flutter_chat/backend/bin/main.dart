import 'package:angel3_framework/angel3_framework.dart';
import 'package:angel3_framework/http.dart';
import 'package:angel3_websocket/server.dart';
import 'package:common/common.dart';
import 'package:logging/logging.dart';

void main() async {
  var app = Angel();
  var http = AngelHttp(app);
  var ws = AngelWebSocket(app, sendErrors: !app.environment.isProduction);

  // Mount the necessary routes
  app.get('/ws', ws.handleRequest);
  app.fallback((req, res) => throw AngelHttpException.notFound());

  // Think of socket.io - this callback is called whenever a client connects.
  ws.onConnection.listen((socket) {
    var req = socket.request;

    // Data a client sends that is not a valid user or message is answered
    // with an error, rather than throwing: an uncaught error in a listener
    // would stop the server.
    T? parse<T>(T Function(Map) fromMap, Map? data) {
      try {
        return fromMap(data ?? {});
      } on FormatException catch (e) {
        socket.sendError(AngelHttpException.badRequest(message: e.message));
        return null;
      } on TypeError {
        // A value of another type than the field's, e.g. a number as a name.
        socket.sendError(
          AngelHttpException.badRequest(message: 'Invalid data.'),
        );
        return null;
      }
    }

    // Let everyone know when the user signs on.
    socket.on['sign_in'].listen((data) {
      if (!req.container!.has<User>()) {
        var user = parse((map) {
          var user = UserSerializer.fromMap(map);
          // An avatar that is not base64 text is read as null, and a user
          // without one cannot be sent to the clients.
          if (user.avatarBytes == null) {
            throw FormatException("Invalid field 'avatar_bytes' on User.");
          }
          return user;
        }, data);
        if (user == null) return;
        req.container!.registerSingleton(user);
        socket.send('signed_in', user);
        ws.batchEvent(WebSocketEvent(eventName: 'user_joined', data: user));
      }
    });

    // Listen for when the user sends a message, and simply broadcast it to the world.
    socket.on['message'].listen((data) {
      if (req.container!.has<User>()) {
        // Make sure they are signed in
        var user = req.container!.make<User>();
        var message = parse((map) {
          var message = MessageSerializer.fromMap(map);
          // As with an avatar, an image that is not base64 text is read as
          // null: tell the sender, rather than drop the image.
          if (map['image_bytes'] != null && message.imageBytes == null) {
            throw FormatException("Invalid field 'image_bytes' on Message.");
          }
          return message;
        }, data);
        if (message == null) return;

        // Attach user info to the message
        message = message.copyWith(user: user);

        // Broadcast it
        ws.batchEvent(WebSocketEvent(eventName: 'message', data: message));
      }
    });

    // Broadcast an event when the user leaves.
    socket.onClose.listen((_) {
      if (req.container!.has<User>()) {
        var user = req.container!.make<User>();
        ws.batchEvent(WebSocketEvent(eventName: 'user_left', data: user));
      }
    });
  });

  app.logger = Logger('backend')
    ..onRecord.listen((rec) {
      print(rec);
      if (rec.error != null) print(rec.error);
      if (rec.stackTrace != null) print(rec.stackTrace);
    });

  await http.startServer('127.0.0.1', 3000);
  print('Listening at ${http.uri}');
}
