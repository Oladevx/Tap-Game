import 'package:flutter_test/flutter_test.dart';
import 'package:flame/game.dart';
import 'package:tap_escape/game/tap_escape_game.dart';
import 'package:tap_escape/components/obstacle_component.dart';
import 'package:tap_escape/providers/game_state_notifier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Obstacle and Spawner Tests', () {
    testWidgets('Obstacles scroll left at current game speed and despawn', (WidgetTester tester) async {
      final game = TapEscapeGame(stateNotifier: GameStateNotifier());
      game.onGameResize(Vector2(800, 600));
      
      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();

      // Initially, there should be no obstacles (apart from whatever auto-spawns,
      // but spawnTimer starts at 0.0 and requires at least 2.0 seconds)
      expect(game.children.whereType<ObstacleComponent>().length, equals(0));

      // Manually add an obstacle of type danfo
      final obstacle = ObstacleComponent(type: ObstacleType.danfo);
      game.addLater(obstacle);
      
      // Let Flame process the component load & mount
      game.update(0.0);
      await tester.pump();
      await tester.pump();

      // Verify it's added and starts at x = 800 (right edge of screen)
      expect(game.children.whereType<ObstacleComponent>().length, equals(1));
      expect(obstacle.position.x, equals(800.0));
      expect(obstacle.position.y, equals(600.0 - 42.0 - 20.0)); // Grounded bottom edge of lane

      // Update by 1 second. Scroll speed is 200.0 px/s.
      // Position x should become 800 - 200 * 1 = 600
      game.update(1.0);
      expect(obstacle.position.x, equals(600.0));

      // Move it near the left edge and update it to exit the screen.
      // Size width is 80. So it exits when x + 80 < 0, i.e., x < -80.
      obstacle.position.x = -79.0;
      game.update(0.01); // 200 * 0.01 = 2 px. x becomes -81.0
      
      // Process cleanup removal in game
      game.update(0.0);
      await tester.pump();
      await tester.pump();
      
      expect(game.children.whereType<ObstacleComponent>().length, equals(0));
    });

    testWidgets('Scroll speed scales up over time', (WidgetTester tester) async {
      final game = TapEscapeGame(stateNotifier: GameStateNotifier());
      game.onGameResize(Vector2(800, 600));
      
      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();

      expect(game.currentSpeed, equals(200.0));

      // Update by 9.9 seconds -> speed should remain 200.0
      game.update(9.9);
      expect(game.currentSpeed, equals(200.0));

      // Update by 0.2s to reach 10.1s total -> speed should become 210.0
      game.update(0.2);
      expect(game.currentSpeed, equals(210.0));

      // Update by 10s to reach 20.1s -> speed should become 220.0
      game.update(10.0);
      expect(game.currentSpeed, equals(220.0));

      // Reset should return speed to 200.0 and gameTime to 0.0
      game.reset();
      expect(game.currentSpeed, equals(200.0));
      expect(game.gameTime, equals(0.0));
    });

    testWidgets('Spawn interval decreases over time down to min 0.7s', (WidgetTester tester) async {
      final game = TapEscapeGame(stateNotifier: GameStateNotifier());
      game.onGameResize(Vector2(800, 600));
      
      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();
      
      final spawner = game.spawner;
      spawner.testMode = true;

      // At gameTime = 0.0, step = 0, interval = 2.0s
      spawner.spawnTimer = 1.9;
      game.update(0.09); // timer = 1.99, no spawn
      expect(game.children.whereType<ObstacleComponent>().length, equals(0));
      
      game.update(0.02); // timer = 2.01, spawn triggers
      await tester.pump();
      await tester.pump();
      expect(game.children.whereType<ObstacleComponent>().length, equals(1));
      expect(spawner.spawnTimer, equals(0.0));

      // Advance gameTime to 20 seconds (step = 20 / 5 = 4)
      // interval = 2.0 - 4 * 0.05 = 1.8s
      game.reset();
      game.gameTime = 20.0; // Directly set clock to prevent middle spawns!
      
      spawner.spawnTimer = 1.7;
      game.update(0.09); // 1.79 -> no spawn
      expect(game.children.whereType<ObstacleComponent>().length, equals(0));
      
      game.update(0.02); // 1.81 -> spawn triggers
      await tester.pump();
      await tester.pump();
      expect(game.children.whereType<ObstacleComponent>().length, equals(1));

      // Advance gameTime to 150 seconds (step = 150 / 5 = 30)
      // interval = 2.0 - 30 * 0.05 = 0.5s -> should clamp to min 0.7s
      game.reset();
      game.gameTime = 150.0; // Directly set clock to prevent middle spawns!
      
      spawner.spawnTimer = 0.6;
      game.update(0.09); // 0.69 -> no spawn
      expect(game.children.whereType<ObstacleComponent>().length, equals(0));
      
      game.update(0.02); // 0.71 -> spawn triggers
      await tester.pump();
      await tester.pump();
      expect(game.children.whereType<ObstacleComponent>().length, equals(1));
    });
  });
}
