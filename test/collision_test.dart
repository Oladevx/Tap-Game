import 'package:flutter_test/flutter_test.dart';
import 'package:flame/game.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tap_escape/game/tap_escape_game.dart';
import 'package:tap_escape/components/obstacle_component.dart';
import 'package:tap_escape/providers/game_state_notifier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Collision & Score Tracking Tests', () {
    testWidgets('Survival score increments over time (time survived in seconds * 10)', (WidgetTester tester) async {
      final notifier = GameStateNotifier();
      final game = TapEscapeGame(stateNotifier: notifier);
      game.onGameResize(Vector2(800, 600));

      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();

      expect(notifier.score, equals(0));
      expect(notifier.isGameOver, isFalse);

      // Advance by 1.5 seconds -> score should be (1.5 * 10).toInt() = 15
      game.update(1.5);
      expect(notifier.score, equals(15));
      expect(notifier.isGameOver, isFalse);

      // Advance by another 2.3 seconds (total 3.8s) -> score should be 38
      game.update(2.3);
      expect(notifier.score, equals(38));
      expect(notifier.isGameOver, isFalse);
    });

    testWidgets('Collision between Player and Obstacle triggers Game Over', (WidgetTester tester) async {
      final notifier = GameStateNotifier();
      final game = TapEscapeGame(stateNotifier: notifier);
      game.onGameResize(Vector2(800, 600));

      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();

      // Clear any spawned obstacles initially to control the test setup
      final spawnedObstacles = game.children.whereType<ObstacleComponent>().toList();
      game.removeAll(spawnedObstacles);
      game.update(0.0);
      await tester.pump();

      // Create an obstacle at the player's exact starting position to force collision
      // Player is at x = 800 * 0.25 - 80 / 2 = 160.0
      // Player is at y = 600 * 0.5 - 40 / 2 = 280.0
      final obstacle = ObstacleComponent(type: ObstacleType.danfo);
      // Wait for it to be mounted so size is assigned
      game.addLater(obstacle);
      game.update(0.0);
      await tester.pump();
      await tester.pump();

      // Move the obstacle directly overlapping the player
      obstacle.position = game.player.position.clone();

      expect(notifier.isGameOver, isFalse);

      // Advance game to trigger collision pass
      game.update(0.1);
      await tester.pump();

      // Collision should have triggered game over
      expect(notifier.isGameOver, isTrue);
    });

    testWidgets('After Game Over: updates are paused, scores and positions do not advance', (WidgetTester tester) async {
      final notifier = GameStateNotifier();
      final game = TapEscapeGame(stateNotifier: notifier);
      game.onGameResize(Vector2(800, 600));

      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();

      // Trigger game over manually
      game.triggerGameOver();
      expect(notifier.isGameOver, isTrue);
      final finalScore = notifier.score;

      final playerYBeforeUpdate = game.player.position.y;

      // Update game loop by 1.0 second
      game.update(1.0);
      await tester.pump();

      // Score should not have changed
      expect(notifier.score, equals(finalScore));

      // Player should not have fallen due to gravity (updates are paused)
      expect(game.player.position.y, equals(playerYBeforeUpdate));
    });

    testWidgets('Resetting the game restores initial values', (WidgetTester tester) async {
      final notifier = GameStateNotifier();
      final game = TapEscapeGame(stateNotifier: notifier);
      game.onGameResize(Vector2(800, 600));

      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();

      // Advance and trigger game over
      game.update(2.5);
      expect(notifier.score, equals(25));

      game.triggerGameOver();
      expect(notifier.isGameOver, isTrue);

      // Reset game
      game.resetGame();
      await tester.pump();

      expect(notifier.isGameOver, isFalse);
      expect(notifier.score, equals(0));
      expect(game.gameTime, equals(0.0));
      expect(game.currentSpeed, equals(200.0));
    });

    testWidgets('ScoreService saves and loads bestScore correctly across game overs', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({'best_score': 50});

      final notifier = GameStateNotifier();
      await notifier.initialize();
      expect(notifier.bestScore, equals(50));

      final game = TapEscapeGame(stateNotifier: notifier);
      game.onGameResize(Vector2(800, 600));

      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();

      // Advance game and trigger game over with score of 30 -> best score remains 50
      game.update(3.0);
      game.triggerGameOver();
      expect(notifier.score, equals(30));
      expect(notifier.bestScore, equals(50));

      // Reset and survive longer (score of 70) -> best score should update to 70
      game.resetGame();
      game.update(7.0);
      game.triggerGameOver();
      expect(notifier.score, equals(70));
      expect(notifier.bestScore, equals(70));
    });

    testWidgets('Score milestones trigger appropriate toasts and clear after 1.5 seconds', (WidgetTester tester) async {
      final notifier = GameStateNotifier();

      expect(notifier.activeMilestoneText, isNull);

      // Advance score to 99 -> no milestone yet
      notifier.updateScore(99);
      expect(notifier.activeMilestoneText, isNull);

      // Advance to 100 -> triggers "Omo you dey try!" toast
      notifier.updateScore(100);
      expect(notifier.activeMilestoneText, equals('Omo you dey try!'));

      // Advance to 101 -> toast stays
      notifier.updateScore(101);
      expect(notifier.activeMilestoneText, equals('Omo you dey try!'));

      // Tick milestone toast timer by 1.6 seconds -> toast clears automatically
      notifier.tickMilestoneToast(1.6);
      expect(notifier.activeMilestoneText, isNull);

      // Advance to 250 -> triggers "E don do! You too much!" toast
      notifier.updateScore(250);
      expect(notifier.activeMilestoneText, equals('E don do! You too much!'));

      // Reset game -> clears milestones and toasts
      notifier.reset();
      expect(notifier.activeMilestoneText, isNull);

      // Survive to 100 again -> triggers toast again because achieved milestones were reset
      notifier.updateScore(100);
      expect(notifier.activeMilestoneText, equals('Omo you dey try!'));
    });

    testWidgets('GameOver count increments and persists across resets', (WidgetTester tester) async {
      final notifier = GameStateNotifier();
      expect(notifier.gameOverCount, equals(0));

      notifier.gameOver(10);
      expect(notifier.gameOverCount, equals(1));

      notifier.reset();
      expect(notifier.gameOverCount, equals(1)); // should not reset

      notifier.gameOver(20);
      expect(notifier.gameOverCount, equals(2));
    });

  });
}
