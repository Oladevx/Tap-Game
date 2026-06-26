import 'dart:async';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../components/player_component.dart';
import '../components/obstacle_component.dart';
import '../components/obstacle_spawner.dart';
import '../components/parallax_background.dart';
import '../components/foreground_parallax.dart';
import '../components/street_sign.dart';
import '../components/power_up_component.dart';
import '../components/federal_highway_sign.dart';
import '../components/coin_component.dart';
import '../components/agbero_component.dart';
import '../components/hazard_components.dart';
import '../components/bus_stop_component.dart';
import '../providers/game_state_notifier.dart';
import '../services/audio_synth.dart';

class TapEscapeGame extends FlameGame with TapCallbacks, HasCollisionDetection {
  final GameStateNotifier stateNotifier;

  late final PlayerComponent player;
  late final ObstacleSpawner spawner;

  TextComponent? currentScoreText;
  TextComponent? bestScoreText;
  TextComponent? coinHudText;

  double currentSpeed = 200.0;
  double gameTime = 0.0;
  double signTimer = 10.0;
  int _lastSignIndex = 0;
  String _lastCity = 'lagos';

  // Custom component queues to avoid ConcurrentModificationError in tests/custom loops
  final List<Component> pendingAdditions = [];
  final List<Component> pendingRemovals = [];

  TapEscapeGame({required this.stateNotifier}) : super();

  void addLater(Component component) {
    pendingAdditions.add(component);
  }

  void removeLater(Component component) {
    pendingRemovals.add(component);
  }

  @override
  FutureOr<void> onLoad() async {
    await super.onLoad();

    // Add ParallaxBackground (rendered behind other components)
    await add(ParallaxBackground());

    // Add ForegroundParallax (rendered in front of other components, priority = 10)
    await add(ForegroundParallax());

    // Instantiate and add PlayerComponent
    player = PlayerComponent();
    await add(player);

    // Instantiate and add ObstacleSpawner
    spawner = ObstacleSpawner();
    await add(spawner);

    // Initialize HUD Text Components styled for Lagos arcade vibes
    final scoreStyle = TextStyle(
      fontSize: 20.0,
      fontWeight: FontWeight.w900,
      color: Colors.white,
      shadows: [
        Shadow(
          blurRadius: 4.0,
          color: const Color(0x80000000), // Black with 50% opacity
          offset: const Offset(2.0, 2.0),
        ),
      ],
    );

    final bestStyle = TextStyle(
      fontSize: 16.0,
      fontWeight: FontWeight.bold,
      color: const Color(0xFFF2A900), // Premium Danfo Yellow
      shadows: [
        Shadow(
          blurRadius: 4.0,
          color: const Color(0x80000000), // Black with 50% opacity
          offset: const Offset(1.5, 1.5),
        ),
      ],
    );

    currentScoreText = TextComponent(
      text: 'SCORE: 0',
      textRenderer: TextPaint(style: scoreStyle),
      anchor: Anchor.topRight,
    );

    bestScoreText = TextComponent(
      text: 'BEST: 0',
      textRenderer: TextPaint(style: bestStyle),
      anchor: Anchor.topRight,
    );

    final coinStyle = TextStyle(
      fontSize: 16.0,
      fontWeight: FontWeight.bold,
      color: const Color(0xFFFFD700),
      shadows: [
        Shadow(
          blurRadius: 4.0,
          color: const Color(0x80000000),
          offset: const Offset(1.5, 1.5),
        ),
      ],
    );
    coinHudText = TextComponent(
      text: 'COINS: 0',
      textRenderer: TextPaint(style: coinStyle),
      anchor: Anchor.topRight,
    );

    await add(currentScoreText!);
    await add(bestScoreText!);
    await add(coinHudText!);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (size.x > 0) {
      // Position HUD components in the top-right corner with elegant margins
      currentScoreText?.position = Vector2(size.x - 24, 24);
      bestScoreText?.position = Vector2(size.x - 24, 54);
      coinHudText?.position = Vector2(size.x - 24, 80);
    }
  }

  @override
  void update(double dt) {
    // Update live TextComponents on every frame, even when paused
    currentScoreText?.text = 'SCORE: ${stateNotifier.score}';
    bestScoreText?.text = 'BEST: ${stateNotifier.bestScore}';
    coinHudText?.text = '\u00A2 ${stateNotifier.danfoCoins}';

    // Tick the active milestone toast timer using virtual frame dt
    if (stateNotifier.activeMilestoneText != null) {
      stateNotifier.tickMilestoneToast(dt);
    }

    // If game is over or paused, freeze the game loop (stop updates, physics, and spawner)
    if (stateNotifier.isGameOver || stateNotifier.isPaused) return;

    super.update(dt);

    gameTime += dt;
    signTimer += dt;
    if (signTimer >= 15.0) {
      signTimer = 0.0;
      spawnStreetSign();
    }

    // Update the survival score: Survival time in seconds multiplied by 10
    stateNotifier.updateScore((gameTime * 10).toInt());

    final currentCity = stateNotifier.getActiveCityForScore(stateNotifier.score);
    if (currentCity != _lastCity) {
      _lastCity = currentCity;
      final stateNames = {
        'lagos': 'LAGOS STATE',
        'ibadan': 'OYO STATE (IBADAN)',
        'benin': 'EDO STATE (BENIN)',
        'enugu': 'ENUGU STATE',
        'calabar': 'CROSS RIVER STATE',
        'ph': 'RIVERS STATE (PH)',
        'lokoja': 'KOGI STATE (LOKOJA)',
        'abuja': 'F.C.T. ABUJA',
        'kaduna': 'KADUNA STATE',
        'kano': 'KANO STATE',
        'zaria': 'KADUNA STATE (ZARIA)',
        'katsina': 'KATSINA STATE',
        'sokoto': 'SOKOTO STATE',
        'cotonou': 'COTONOU, BENIN REP.',
        'lome': 'LOMÉ, TOGO REP.',
        'accra': 'ACCRA, GHANA',
        'abidjan': 'ABIDJAN, CÔTE D\'IVOIRE',
      };
      final stateName = stateNames[currentCity] ?? currentCity.toUpperCase();
      addLater(FederalHighwaySignComponent(cityName: currentCity, stateName: stateName));
    }

    // Scroll speed increases by 10px/sec every 10 seconds of gameplay
    final timeStep = (gameTime / 10.0).floor();
    double baseSpeed = player.isTurbo
        ? (200.0 + (timeStep * 10.0)) * 2.5
        : 200.0 + (timeStep * 10.0);
    if (player.isInFlood) {
      baseSpeed *= 0.5;
    }
    currentSpeed = baseSpeed;

    // Process queued removals and additions outside of the active iteration loop
    if (pendingRemovals.isNotEmpty) {
      final uniqueRemovals = pendingRemovals.toSet().where((c) => c.parent == this).toList();
      if (uniqueRemovals.isNotEmpty) {
        removeAll(uniqueRemovals);
      }
      pendingRemovals.clear();
    }
    if (pendingAdditions.isNotEmpty) {
      final uniqueAdditions = pendingAdditions.toSet().where((c) => c.parent == null).toList();
      if (uniqueAdditions.isNotEmpty) {
        addAll(uniqueAdditions);
      }
      pendingAdditions.clear();
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    // Ignore input if the game is over or paused
    if (stateNotifier.isGameOver || stateNotifier.isPaused) return;

    super.onTapDown(event);
    player.jump();
  }

  /// Triggers the game over sequence, recording the final survival score.
  void triggerGameOver() {
    stateNotifier.gameOver((gameTime * 10).toInt());
    AudioSynth.stopMusic();
  }

  /// Resets the game state back to initial values (speed, time, position)
  /// and clears all active obstacles from the canvas.
  void reset() {
    // Reset notifier state
    stateNotifier.reset();

    // Set starting gameTime to 0.0 so speed progression starts from baseline,
    // and score is (gameTime * 10).
    gameTime = 0.0;
    currentSpeed = 200.0;
    signTimer = 10.0; // reset sign timer

    // Set the correct starting city
    _lastCity = 'lagos';

    // Clear pending queues
    pendingAdditions.clear();
    pendingRemovals.clear();

    if (isLoaded) {
      // Reset spawner and player position
      spawner.reset();
      player.resetPosition();

      // Remove all active obstacles safely using toList() to prevent concurrent iteration modification
      final activeObstacles = children.whereType<ObstacleComponent>().toList();
      for (final obstacle in activeObstacles) {
        obstacle.isPendingRemoval = true;
      }
      removeAll(activeObstacles);

      // Remove all active street signs
      final activeSigns = children.whereType<StreetSignComponent>().toList();
      removeAll(activeSigns);

      // Remove all active power-ups
      final activePowerUps = children.whereType<PowerUpComponent>().toList();
      for (final p in activePowerUps) {
        p.isPendingRemoval = true;
      }
      removeAll(activePowerUps);

      // Remove all active coins
      final activeCoins = children.whereType<CoinComponent>().toList();
      for (final coin in activeCoins) {
        coin.isPendingRemoval = true;
      }
      removeAll(activeCoins);

      // Remove all active highway signs
      final activeHighwaySigns = children.whereType<FederalHighwaySignComponent>().toList();
      for (final sign in activeHighwaySigns) {
        sign.isPendingRemoval = true;
      }
      removeAll(activeHighwaySigns);

      // Remove all active Agberos
      final activeAgberos = children.whereType<AgberoComponent>().toList();
      for (final a in activeAgberos) {
        a.isPendingRemoval = true;
      }
      removeAll(activeAgberos);

      // Remove all active flood and checkpoint hazards
      final activeFloods = children.whereType<FloodComponent>().toList();
      removeAll(activeFloods);
      final activeCheckpoints = children.whereType<CheckpointComponent>().toList();
      removeAll(activeCheckpoints);

      // Remove all active bus stops
      final activeBusStops = children.whereType<BusStopComponent>().toList();
      removeAll(activeBusStops);
    }
  }

  /// RESTARTS the Flame game, resetting scores, speed, interval step timers,
  /// and clearing all active obstacle components.
  void resetGame() {
    reset();
  }

  static const List<String> _landmarks = [
    'OJUELEGBA',
    'IKEJA',
    'OBALENDE',
    '3RD MAINLAND',
    'LEKKI TOLL',
    'MARYLAND',
    'MILE 2',
    'YABA',
  ];

  void spawnStreetSign() {
    final text = _landmarks[_lastSignIndex % _landmarks.length];
    _lastSignIndex++;
    addLater(StreetSignComponent(text: text));
  }

  @override
  Color backgroundColor() {
    // Elegant dark orange/brown background color suited for a Lagos street sunset vibe
    return const Color(0xFF1E1005);
  }
}
