import 'package:flutter_test/flutter_test.dart';
import 'package:flame/game.dart';
import 'package:tap_escape/game/tap_escape_game.dart';
import 'package:tap_escape/providers/game_state_notifier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PlayerComponent Physics Tests', () {
    testWidgets('Gravity pulls the player down and clamps at bottom', (WidgetTester tester) async {
      final game = TapEscapeGame(stateNotifier: GameStateNotifier());
      game.onGameResize(Vector2(800, 600));
      
      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();
      
      final player = game.player;
      
      // Initially, player should be vertically centered (y = 300 - playerSize.y / 2 = 280)
      expect(player.position.y, equals(280.0));
      expect(player.velocityY, equals(0.0));
      
      // Update by 0.1s -> velocityY should increase by gravity * 0.1 = 120
      // position.y should increase by velocityY * 0.1 = 12
      game.update(0.1);
      expect(player.velocityY, closeTo(120.0, 0.001));
      expect(player.position.y, closeTo(292.0, 0.001));
      
      // Update by a long duration to hit bottom clamp (y = 600 - 40 - 20 = 540)
      game.update(2.0);
      expect(player.position.y, equals(540.0));
      expect(player.velocityY, equals(0.0));
      expect(player.jumpCount, equals(0));
    });

    testWidgets('Single Jump logic works', (WidgetTester tester) async {
      final game = TapEscapeGame(stateNotifier: GameStateNotifier());
      game.onGameResize(Vector2(800, 600));
      
      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();
      
      final player = game.player;
      
      // Let it fall to the bottom first
      game.update(2.0);
      expect(player.position.y, equals(540.0));
      expect(player.jumpCount, equals(0));
      
      // Jump once
      player.jump();
      expect(player.jumpCount, equals(1));
      expect(player.velocityY, equals(-500.0));
      
      // Update game loop -> player should move up
      game.update(0.1);
      // velocityY = -500 + 120 = -380
      // position.y = 540 - 380 * 0.1 = 502
      expect(player.velocityY, closeTo(-380.0, 0.001));
      expect(player.position.y, closeTo(502.0, 0.001));
    });

    testWidgets('Double Jump works if within 300ms', (WidgetTester tester) async {
      final game = TapEscapeGame(stateNotifier: GameStateNotifier());
      game.onGameResize(Vector2(800, 600));
      
      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();
      
      final player = game.player;
      
      // Land player
      game.update(2.0);
      
      // First jump
      player.jump();
      expect(player.jumpCount, equals(1));
      expect(player.velocityY, equals(-500.0));
      
      // Simulate small time gap (e.g. 100ms)
      player.lastTapTime = DateTime.now().subtract(const Duration(milliseconds: 100));
      
      // Second jump (should trigger double jump)
      player.jump();
      expect(player.jumpCount, equals(2));
      expect(player.velocityY, equals(-650.0));
      
      // Third jump should be ignored (max 2 jumps)
      player.jump();
      expect(player.jumpCount, equals(2));
      expect(player.velocityY, equals(-650.0));
    });

    testWidgets('Two jumps after 300ms are treated as standard jumps', (WidgetTester tester) async {
      final game = TapEscapeGame(stateNotifier: GameStateNotifier());
      game.onGameResize(Vector2(800, 600));
      
      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();
      
      final player = game.player;
      
      // Land player
      game.update(2.0);
      
      // First jump
      player.jump();
      expect(player.jumpCount, equals(1));
      expect(player.velocityY, equals(-500.0));
      
      // Simulate large time gap (e.g. 500ms)
      player.lastTapTime = DateTime.now().subtract(const Duration(milliseconds: 500));
      
      // Second jump
      player.jump();
      expect(player.jumpCount, equals(2));
      expect(player.velocityY, equals(-500.0)); // standard impulse, not double jump
    });

    testWidgets('Clamping at the top boundary works', (WidgetTester tester) async {
      final game = TapEscapeGame(stateNotifier: GameStateNotifier());
      game.onGameResize(Vector2(800, 600));
      
      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();
      
      final player = game.player;
      
      // Position player at y = 10, with high upward velocity
      player.position.y = 10.0;
      player.velocityY = -200.0;
      
      // Update by 0.1s -> velocityY becomes -200 + 120 = -80
      // position.y becomes 10 - 8 = 2 -> still > 0, not clamped yet
      game.update(0.1);
      expect(player.position.y, closeTo(2.0, 0.001));
      
      // Give it another high upward impulse to cross top of screen
      player.velocityY = -100.0;
      game.update(0.1);
      
      player.velocityY = -500.0;
      game.update(0.01);
      // velocityY = -500 + 12 = -488
      // position.y = 4 - 4.88 = -0.88 -> clamps to 0
      expect(player.position.y, equals(0.0));
      expect(player.velocityY, equals(0.0));
    });
  });
}
