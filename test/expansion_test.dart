import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flame/game.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tap_escape/game/tap_escape_game.dart';
import 'package:tap_escape/providers/game_state_notifier.dart';
import 'package:tap_escape/components/coin_component.dart';
import 'package:tap_escape/components/player_component.dart';
import 'package:tap_escape/components/agbero_component.dart';
import 'package:tap_escape/components/power_up_component.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Major Game Expansion Feature Tests', () {
    setUpAll(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'),
        (MethodCall methodCall) async => null,
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'),
        (MethodCall methodCall) async => null,
      );
    });

    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Purchase and select playable vehicles', () {
      final notifier = GameStateNotifier();
      expect(notifier.selectedVehicle, equals('danfo'));
      expect(notifier.unlockedVehicles, contains('danfo'));

      // Cannot buy Okada without enough coins
      final buyOkadaFail = notifier.buyVehicle('okada', 120);
      expect(buyOkadaFail, isFalse);

      // Earn coins and buy
      for (int i = 0; i < 150; i++) {
        notifier.collectCoin();
      }
      expect(notifier.danfoCoins, equals(150));

      final buyOkadaSuccess = notifier.buyVehicle('okada', 120);
      expect(buyOkadaSuccess, isTrue);
      expect(notifier.danfoCoins, equals(30));
      expect(notifier.unlockedVehicles, contains('okada'));

      // Select it
      notifier.selectVehicle('okada');
      expect(notifier.selectedVehicle, equals('okada'));
    });

    test('Delivery Bicycle applies a 1.5x score multiplier', () {
      final notifier = GameStateNotifier();
      
      // Earn enough to buy bicycle
      for (int i = 0; i < 300; i++) {
        notifier.collectCoin();
      }
      final buyBike = notifier.buyVehicle('bicycle', 300);
      expect(buyBike, isTrue);

      notifier.selectVehicle('bicycle');
      expect(notifier.selectedVehicle, equals('bicycle'));

      // Ground score calculation:
      notifier.reset(); // reset score to 0
      notifier.updateScore(100);
      
      // With 0 tire level and bicycle equipped, score should be 100 * 1.5 = 150
      expect(notifier.score, equals(150));
    });

    testWidgets('Agbero tax collector steals coins and clings to the vehicle', (WidgetTester tester) async {
      final notifier = GameStateNotifier();
      final game = TapEscapeGame(stateNotifier: notifier);
      game.onGameResize(Vector2(800, 600));

      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();

      // Give player some coins
      for (int i = 0; i < 20; i++) {
        notifier.collectCoin();
      }
      expect(notifier.danfoCoins, equals(20));

      final player = game.player;
      player.position = Vector2(100, 100);

      // Spawn Agbero at overlapping position
      final agbero = AgberoComponent();
      game.addLater(agbero);
      game.update(0.0);
      await tester.pump();
      await tester.pump();

      // Place them overlapping and trigger collision
      agbero.position = player.position.clone();
      game.currentSpeed = 0.0;

      game.update(0.001);
      await tester.pump();

      // Verify that coins were deducted by 10
      expect(notifier.danfoCoins, equals(10));
      // Verify Agbero is clinging
      expect(agbero.isClinging, isTrue);
    });

    testWidgets('Naira Magnet powerup pulls coins within 150px radius', (WidgetTester tester) async {
      final notifier = GameStateNotifier();
      final game = TapEscapeGame(stateNotifier: notifier);
      game.onGameResize(Vector2(800, 600));

      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();

      final player = game.player;
      player.position = Vector2(100, 100);

      // Activate magnet
      notifier.activateMagnet(10.0);
      expect(notifier.isMagnetActive, isTrue);

      // Spawn a coin within 150px (e.g. at x: 200, y: 100, distance is 100px)
      final coin = CoinComponent(spawnY: 100, xOffset: 0.0);
      game.addLater(coin);
      game.update(0.0);
      await tester.pump();
      await tester.pump();

      coin.position = Vector2(200, 100);
      final originalX = coin.position.x;
      game.currentSpeed = 0.0; // Stop automatic scroll speed

      // Update game loop (runs magnet pull logic)
      game.update(0.1);
      await tester.pump();

      // Coin should have been pulled to the left (closer to the player at x: 100)
      expect(coin.position.x, lessThan(originalX));
    });
  });
}
