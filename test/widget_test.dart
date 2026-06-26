import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tap_escape/main.dart';
import 'package:tap_escape/game/tap_escape_game.dart';

void main() {
  testWidgets('Flame GameWidget smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TapEscapeApp());
    await tester.pump();

    // Verify that GameWidget is not initially rendered (HomeScreen is up)
    expect(find.byType(GameWidget<TapEscapeGame>), findsNothing);

    // Tap the 'START RUN' button directly on the home screen
    await tester.tap(find.text('START RUN'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 300));

    // Verify that our GameWidget is now present.
    expect(find.byType(GameWidget<TapEscapeGame>), findsOneWidget);
  });
}
