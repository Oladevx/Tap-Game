import 'dart:math';
import 'package:flame/components.dart';
import '../game/tap_escape_game.dart';
import 'obstacle_component.dart';
import 'power_up_component.dart';
import 'coin_component.dart';
import 'bus_stop_component.dart';
import 'agbero_component.dart';
import 'hazard_components.dart';

class ObstacleSpawner extends Component with HasGameReference<TapEscapeGame> {
  double spawnTimer = 0.0;
  double powerUpTimer = 0.0;
  double coinTimer = 0.0;
  double busStopTimer = 0.0;
  double _nextBusStopInterval = 8.0;
  final Random _random = Random();
  bool testMode = false;

  void reset() {
    spawnTimer = 0.0;
    powerUpTimer = 0.0;
    coinTimer = 0.0;
    busStopTimer = 0.0;
    _nextBusStopInterval = 8.0;
  }

  @override
  void update(double dt) {
    super.update(dt);

    spawnTimer += dt;
    powerUpTimer += dt;
    coinTimer += dt;

    // Calculate current spawn interval:
    // Starts at 2.0s, decreases by 0.05s every 5s of game time, minimum of 0.7s.
    final intervalStep = (game.gameTime / 5.0).floor();
    final currentSpawnInterval = max(0.7, 2.0 - (intervalStep * 0.05));

    if (spawnTimer >= currentSpawnInterval) {
      spawnTimer = 0.0;
      spawnObstacle();
    }

    // Spawn a power-up canister every 14 seconds
    if (powerUpTimer >= 14.0) {
      powerUpTimer = 0.0;
      spawnPowerUp();
    }

    // Spawn a pattern of coins every 5.5 seconds
    if (coinTimer >= 5.5) {
      coinTimer = 0.0;
      spawnCoinsPattern();
    }

    // Spawn a bus stop every 8 to 12 seconds
    busStopTimer += dt;
    if (busStopTimer >= _nextBusStopInterval) {
      busStopTimer = 0.0;
      _nextBusStopInterval = 8.0 + _random.nextDouble() * 4.0;
      spawnBusStop();
    }
  }

  void spawnObstacle() {
    final score = game.stateNotifier.score;

    // In test mode, always spawn standard obstacles for deterministic assertions
    if (testMode) {
      final types = List<ObstacleType>.from(ObstacleType.values);
      if (score < 200) {
        types.remove(ObstacleType.okada);
      }
      final randomType = types[_random.nextInt(types.length)];
      final obstacle = ObstacleComponent(type: randomType);
      game.addLater(obstacle);
      return;
    }

    // Ground phase: spawn standard obstacles or new hazards/Agbero
    final randVal = _random.nextDouble();
    if (randVal < 0.15 && score >= 500) {
      // Spawn Agbero
      game.addLater(AgberoComponent());
    } else if (randVal < 0.30 && score >= 300) {
      // Spawn Flood
      game.addLater(FloodComponent());
    } else if (randVal < 0.45 && score >= 700) {
      // Spawn Checkpoint
      game.addLater(CheckpointComponent());
    } else {
      // Standard ObstacleComponent
      final types = List<ObstacleType>.from(ObstacleType.values);
      if (score < 200) {
        types.remove(ObstacleType.okada);
      }
      final randomType = types[_random.nextInt(types.length)];
      final obstacle = ObstacleComponent(type: randomType);
      game.addLater(obstacle);
    }
  }

  void spawnPowerUp() {
    final types = PowerUpType.values;
    final randomType = types[_random.nextInt(types.length)];
    final powerUp = PowerUpComponent(type: randomType);
    game.addLater(powerUp);
  }

  void spawnBusStop() {
    final busStop = BusStopComponent();
    game.addLater(busStop);
  }

  void spawnCoinsPattern() {
    final patternType = _random.nextInt(3); // 0: line, 1: arc, 2: diagonal
    
    // Choose a baseline Y for the coin pattern
    final double baseY = game.size.y - 20.0 - 18.0; // ground level baseline Y
    final int coinCount = 3 + _random.nextInt(2); // 3 or 4 coins
    final double spacing = 45.0;

    for (int i = 0; i < coinCount; i++) {
      double targetY = baseY;
      
      // Ground patterns: horizontal line (0), jump arc (1), or diagonal slope (2)
      final double midY = baseY - 45.0;
      final double highY = baseY - 90.0;
      if (patternType == 0) {
        targetY = midY;
      } else if (patternType == 1) {
        if (i == 0 || i == coinCount - 1) {
          targetY = midY;
        } else {
          targetY = highY;
        }
      } else {
        targetY = baseY - (i * 25.0);
      }

      final coin = CoinComponent(spawnY: targetY, xOffset: i * spacing);
      game.addLater(coin);
    }
  }
}
