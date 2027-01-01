import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_chat/main.dart';
import 'package:flutter_chat/widgets/chat_app.dart';
import 'package:flutter_chat/widgets/chat_home.dart';

void main() {
  testWidgets('shows a progress indicator while connecting', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ChatApp()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Closes the client, and lets the connection attempt's timer run out.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('can be left while connected, and starts anew', (tester) async {
    var container = ProviderContainer();
    addTearDown(container.dispose);
    Future<void> show(Widget child) => tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: child),
    );

    await show(const ChatApp());
    container.read(chatStateProvider.notifier).set(ChatState.isConnected);
    await tester.pump();
    await show(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
    expect(tester.takeException(), isNull);
    expect(container.read(chatStateProvider), ChatState.isNotConnected);
  });

  testWidgets('shows the state of the connection as it changes', (
    tester,
  ) async {
    var container = ProviderContainer();
    addTearDown(container.dispose);

    // The panel alone, as `ChatHome` connects to a server.
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ChatPanel()),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    container.read(chatStateProvider.notifier).set(ChatState.isConnected);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.textContaining('isConnected'), findsOneWidget);

    container.read(chatStateProvider.notifier).set(ChatState.hasError);
    await tester.pump();
    expect(find.textContaining('Something went wrong'), findsOneWidget);
  });
}
