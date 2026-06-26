import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flame/game.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tap_escape/game/tap_escape_game.dart';
import 'package:tap_escape/providers/game_state_notifier.dart';
import 'package:tap_escape/components/coin_component.dart';
import 'package:tap_escape/components/player_component.dart';
import 'package:tap_escape/components/bus_stop_component.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Garage Shop and Coin Collection Tests', () {
    setUpAll(() {
      // Mock the audioplayers method channels to prevent MissingPluginException in tests
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'),
        (MethodCall methodCall) async {
          return null;
        },
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'),
        (MethodCall methodCall) async {
          return null;
        },
      );
    });

    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Coin collection increases balance', () {
      final notifier = GameStateNotifier();
      expect(notifier.danfoCoins, equals(0));

      notifier.collectCoin();
      expect(notifier.danfoCoins, equals(1));
    });

    test('Mute toggle toggles state', () {
      final notifier = GameStateNotifier();
      expect(notifier.isMuted, isFalse);

      notifier.toggleMute();
      expect(notifier.isMuted, isTrue);

      notifier.toggleMute();
      expect(notifier.isMuted, isFalse);
    });

    test('Skin purchases and selections require coins and update state', () {
      final notifier = GameStateNotifier();
      expect(notifier.selectedSkin, equals('yellow'));
      expect(notifier.unlockedSkins, contains('yellow'));

      // Trying to buy without enough coins fails
      final buyRedFail = notifier.buySkin('red', 100);
      expect(buyRedFail, isFalse);
      expect(notifier.unlockedSkins, isNot(contains('red')));

      // Set coins and try again
      for (int i = 0; i < 100; i++) {
        notifier.collectCoin();
      }
      expect(notifier.danfoCoins, equals(100));

      final buyRedSuccess = notifier.buySkin('red', 100);
      expect(buyRedSuccess, isTrue);
      expect(notifier.danfoCoins, equals(0));
      expect(notifier.unlockedSkins, contains('red'));

      // Selecting locked skin should do nothing
      notifier.selectSkin('blue');
      expect(notifier.selectedSkin, equals('yellow'));

      // Selecting unlocked skin works
      notifier.selectSkin('red');
      expect(notifier.selectedSkin, equals('red'));
    });

    testWidgets('Coin collision with Player collects coin', (WidgetTester tester) async {
      final notifier = GameStateNotifier();
      final game = TapEscapeGame(stateNotifier: notifier);
      game.onGameResize(Vector2(800, 600));

      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();

      expect(notifier.danfoCoins, equals(0));

      // Add player and coin at overlapping positions
      final player = game.player;
      player.position = Vector2(100, 100);
      player.velocityY = 0;

      final coin = CoinComponent(spawnY: 100, xOffset: 0.0);
      game.addLater(coin);
      game.update(0.0);
      await tester.pump();
      await tester.pump();

      // Ensure they overlap and map speed does not separate them
      coin.position = player.position.clone();
      game.currentSpeed = 0.0;
      
      // Update one frame to run collision detection
      game.update(0.001);
      await tester.pump();

      // Coin should be pending removal and coin balance increased
      expect(notifier.danfoCoins, equals(1));
    });

    test('Near-miss coin triggers and commentary', () {
      final notifier = GameStateNotifier();
      expect(notifier.danfoCoins, equals(0));

      notifier.collectNearMissBonus();
      expect(notifier.danfoCoins, equals(3));
    });

    test('Passenger collection and milestone drop-off coins', () {
      final notifier = GameStateNotifier();
      expect(notifier.passengers, equals(0));
      expect(notifier.danfoCoins, equals(0));

      notifier.addPassenger();
      notifier.addPassenger();
      expect(notifier.passengers, equals(2));

      // Milestone drop-off:
      final reward = notifier.dropOffPassengers();
      expect(reward, equals(20)); // 10 coins per passenger
      expect(notifier.passengers, equals(0));
      expect(notifier.danfoCoins, equals(20));
    });

    test('Radio channel cycles correctly', () {
      final notifier = GameStateNotifier();
      expect(notifier.radioChannel, equals(0));

      notifier.nextRadioChannel();
      expect(notifier.radioChannel, equals(1));

      notifier.nextRadioChannel();
      expect(notifier.radioChannel, equals(2));

      notifier.nextRadioChannel();
      expect(notifier.radioChannel, equals(0));
    });

    testWidgets('BusStopComponent collision with Player boarding passengers', (WidgetTester tester) async {
      final notifier = GameStateNotifier();
      final game = TapEscapeGame(stateNotifier: notifier);
      game.onGameResize(Vector2(800, 600));

      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();

      expect(notifier.passengers, equals(0));

      // Add player and bus stop at overlapping positions
      final player = game.player;
      player.position = Vector2(100, 100);

      final busStop = BusStopComponent();
      game.addLater(busStop);
      game.update(0.0);
      await tester.pump();
      await tester.pump();

      // Ensure they overlap and map speed does not separate them
      busStop.position = player.position.clone();
      game.currentSpeed = 0.0;
      
      // Update one frame to run collision detection
      game.update(0.001);
      await tester.pump();

      // Passengers should be collected (either 1 or 2)
      expect(notifier.passengers, greaterThanOrEqualTo(1));
      expect(notifier.passengers, lessThanOrEqualTo(2));
    });
  });
}
