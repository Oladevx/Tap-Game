import 'dart:math' as math;
import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart' show CustomPainter, TextStyle, TextSpan, TextPainter, TextDirection, FontWeight, LinearGradient, Alignment, Colors, Shadow;
import '../game/tap_escape_game.dart';
import '../services/audio_synth.dart';
import 'obstacle_component.dart';
import 'floating_text.dart';
import 'hazard_components.dart';
import 'coin_component.dart';

class PlayerComponent extends PositionComponent
    with HasGameReference<TapEscapeGame>, CollisionCallbacks {
  // Constant size matching a typical Danfo Bus (2:1 aspect ratio)
  static final Vector2 defaultSize = Vector2(80, 40);

  PlayerComponent() : super(size: defaultSize);

  double velocityY = 0.0;
  double gravity = 1200.0;
  double jumpImpulse = -500.0;
  double doubleJumpImpulse = -650.0;
  int jumpCount = 0;
  DateTime? lastTapTime;
  double _particleTime = 0.0;
  double _exhaustTime = 0.0;
  bool _wasInAir = false;
  double _kekeWobbleTime = 0.0;
  bool isInFlood = false;
  double _waveTime = 0.0;

  // Turbo state fields
  double turboTimer = 0.0;
  bool get isTurbo => turboTimer > 0.0;

  void activateTurbo() {
    turboTimer = 4.5;
    AudioSynth.speak("boost");
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Use an inset hitbox to provide fair collision tolerance
    await add(RectangleHitbox(
      position: Vector2(8, 4),
      size: Vector2(size.x - 16, size.y - 8),
    ));
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (other is FloodComponent) {
      isInFlood = true;
    }

    if (other is ObstacleComponent || other is CheckpointComponent) {
      if (other is ObstacleComponent && other.isPendingRemoval) return;
      if (other is CheckpointComponent && other.isPendingRemoval) return;

      // If in turbo boost mode or escort is active, player is invulnerable and smashes obstacles/checkpoints
      if (isTurbo || game.stateNotifier.isEscortActive) {
        if (other is ObstacleComponent) {
          other.isPendingRemoval = true;
          game.removeLater(other);
        } else if (other is CheckpointComponent) {
          other.isPendingRemoval = true;
          game.removeLater(other);
        }
        _emitShieldAbsorbSparks(other.position);
        AudioSynth.playLand();
        return;
      }

      // Check if Chassis Armor Shield is active
      if (game.stateNotifier.shieldLevel > 0) {
        game.stateNotifier.consumeShield();

        // Absorb hit: destroy the obstacle/checkpoint
        if (other is ObstacleComponent) {
          other.isPendingRemoval = true;
          game.removeLater(other);
        } else if (other is CheckpointComponent) {
          other.isPendingRemoval = true;
          game.removeLater(other);
        }

        // Play visual and audio absorption feedback
        _emitShieldAbsorbSparks(other.position);
        AudioSynth.playLand(); // heavy absorb thud tone
        return;
      }

      AudioSynth.playCrash();
      game.triggerGameOver();
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);
    if (other is FloodComponent) {
      isInFlood = false;
    }
  }

  void _emitShieldAbsorbSparks(Vector2 obstaclePos) {
    final random = math.Random();
    for (int i = 0; i < 20; i++) {
      final particle = AcceleratedParticle(
        lifespan: 0.3 + random.nextDouble() * 0.3,
        position: obstaclePos.clone(),
        speed: Vector2(
          (random.nextDouble() - 0.5) * 300,
          (random.nextDouble() - 0.7) * 300,
        ),
        acceleration: Vector2(0, 150),
        child: ComputedParticle(
          renderer: (canvas, particle) {
            final progress = particle.progress;
            final paint = Paint()
              ..color = const Color(0xFF00E5FF).withOpacity((1.0 - progress).clamp(0.0, 1.0));
            canvas.drawCircle(Offset.zero, 3.0 * (1.0 - progress), paint);
          },
        ),
      );
      game.addLater(ParticleSystemComponent(particle: particle));
    }
  }

  @override
  void onMount() {
    super.onMount();
    // Position on the left side of the screen (25% width), vertically centered.
    resetPosition();
  }

  void resetPosition() {
    if (game.size.x > 0) {
      position = Vector2(
        game.size.x * 0.25 - size.x / 2,
        game.size.y * 0.5 - size.y / 2,
      );
    }
    velocityY = 0.0;
    jumpCount = 0;
    lastTapTime = null;
    turboTimer = 0.0; // Reset turbo!
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    // Adjust position if resize occurs when not playing (or reset)
    if (position.x == 0 && position.y == 0 && size.x > 0) {
      resetPosition();
    }
  }

  void jump() {
    final now = DateTime.now();
    bool isDoubleTap = false;
    if (lastTapTime != null) {
      final diff = now.difference(lastTapTime!).inMilliseconds;
      if (diff <= 300) {
        isDoubleTap = true;
      }
    }
    lastTapTime = now;

    // Base physics values customized per vehicle
    double baseJump = -500.0;
    double baseDoubleJump = -650.0;

    final vehicle = game.stateNotifier.selectedVehicle;
    if (vehicle == 'okada') {
      baseJump = -530.0;
      baseDoubleJump = -690.0;
    } else if (vehicle == 'keke') {
      baseJump = -460.0;
      baseDoubleJump = -580.0;
    } else if (vehicle == 'bicycle') {
      baseJump = -400.0;
      baseDoubleJump = -540.0;
    }

    // Apply Engine upgrade jump impulse multiplier (6% per level)
    final engineMulti = 1.0 + (game.stateNotifier.engineLevel * 0.06);

    if (jumpCount < 2) {
      if (jumpCount == 1 && isDoubleTap) {
        velocityY = baseDoubleJump * engineMulti;
        AudioSynth.playDoubleJump();
      } else {
        velocityY = baseJump * engineMulti;
        AudioSynth.playJump();
      }
      jumpCount++;
    }
  }

  @override
  void update(double dt) {
    _waveTime += dt;

    if (turboTimer > 0.0) {
      turboTimer = math.max(0.0, turboTimer - dt);
    }

    // Update player size dynamically based on vehicle type
    Vector2 targetSize;
    final vehicle = game.stateNotifier.selectedVehicle;
    if (vehicle == 'okada') {
      targetSize = Vector2(50, 25);
    } else if (vehicle == 'keke') {
      targetSize = Vector2(65, 38);
    } else if (vehicle == 'bicycle') {
      targetSize = Vector2(42, 25);
    } else {
      targetSize = defaultSize; // 80, 40
    }

    if (size != targetSize) {
      size = targetSize;
      children.whereType<RectangleHitbox>().forEach((h) => h.removeFromParent());
      add(RectangleHitbox(
        position: Vector2(size.x * 0.1, size.y * 0.1),
        size: Vector2(size.x * 0.8, size.y * 0.8),
      ));
    }

    super.update(dt);

    // Tick GameStateNotifier power-up timers
    game.stateNotifier.tickPowerUps(dt);

    // Naira Magnet logic
    if (game.stateNotifier.isMagnetActive && !game.stateNotifier.isGameOver) {
      final coins = game.children.whereType<CoinComponent>();
      final playerCenter = position + size * 0.5;
      for (final coin in coins) {
        if (coin.isPendingRemoval) continue;
        final coinCenter = coin.position + coin.size * 0.5;
        final distance = playerCenter.distanceTo(coinCenter);
        if (distance <= 150.0) {
          final dir = (playerCenter - coinCenter).normalized();
          final pullSpeed = 400.0;
          coin.position += dir * pullSpeed * dt;
          coin.baseY = coin.position.y;
        }
      }
    }

    // Run near-miss proximity checking
    if (!game.stateNotifier.isGameOver && !game.stateNotifier.isPaused && !isTurbo) {
      final obstacles = game.children.whereType<ObstacleComponent>();
      for (final obstacle in obstacles) {
        if (obstacle.isPendingRemoval || obstacle.nearMissProcessed) continue;

        final playerLeft = position.x;
        final playerRight = position.x + size.x;
        final playerTop = position.y;
        final playerBottom = position.y + size.y;

        final obsLeft = obstacle.position.x;
        final obsRight = obstacle.position.x + obstacle.size.x;
        final obsTop = obstacle.position.y;
        final obsBottom = obstacle.position.y + obstacle.size.y;

        final isOverlappingX = playerLeft < obsRight && playerRight > obsLeft;
        final isOverlappingY = playerTop < obsBottom && playerBottom > obsTop;

        if (isOverlappingX && !isOverlappingY) {
          double dy = 0.0;
          if (playerTop > obsBottom) {
            dy = playerTop - obsBottom;
          } else if (obsTop > playerBottom) {
            dy = obsTop - playerBottom;
          }

          if (dy <= 32.0) {
            obstacle.nearMissProcessed = true;
            _triggerNearMiss(obstacle);
          }
        }
      }
    }

    // Apply gravity
    double baseGravity = 1200.0;
    if (vehicle == 'okada') {
      baseGravity = 1450.0; // falls faster
    } else if (vehicle == 'keke') {
      baseGravity = 1100.0;
    } else if (vehicle == 'bicycle') {
      baseGravity = 1000.0; // lighter bike
    }

    if (isInFlood) {
      velocityY = math.sin(_waveTime * 5.0) * 80.0;
    } else {
      velocityY += baseGravity * dt;
    }
    position.y += velocityY * dt;

    final maxY = game.size.y - size.y - 20.0;
    final isOnGround = position.y >= maxY;

    if (position.y < 0) {
      position.y = 0;
      velocityY = 0;
    } else if (position.y > maxY) {
      position.y = maxY;
      velocityY = 0;
      jumpCount = 0;

      final vehicle = game.stateNotifier.selectedVehicle;
      if (vehicle == 'keke') {
        _kekeWobbleTime += dt * 15.0;
        position.y = maxY + (math.sin(_kekeWobbleTime) * 1.5);
      }
    }

    // Trigger sparks and sound when hitting the ground (landing)
    if (isOnGround && _wasInAir && !game.stateNotifier.isGameOver) {
      _emitLandingSparks();
      AudioSynth.playLand();
    }
    _wasInAir = !isOnGround;

    // Emit tailpipe exhaust smoke puffs every 0.15s (or faster flame trail in turbo)
    if (!game.stateNotifier.isGameOver) {
      _exhaustTime += dt;
      final interval = isTurbo ? 0.04 : 0.15;
      if (_exhaustTime >= interval) {
        _exhaustTime = 0.0;
        if (isTurbo) {
          _emitTurboFire();
        } else {
          _emitExhaustSmoke();
        }
      }
    }

    // Emit dust particles behind the bus when on the ground
    if (isOnGround && !game.stateNotifier.isGameOver) {
      _particleTime += dt;
      if (_particleTime >= 0.08) {
        _particleTime = 0.0;
        _emitDustParticle();
      }
    }
  }

  void _emitTurboFire() {
    final random = math.Random();
    final spawnPos = position + Vector2(4, size.y * 0.75);

    final particle = AcceleratedParticle(
      lifespan: 0.3 + random.nextDouble() * 0.2,
      position: spawnPos,
      speed: Vector2(
        -game.currentSpeed - 150 - random.nextDouble() * 150,
        (random.nextDouble() - 0.5) * 40,
      ),
      acceleration: Vector2(-100, 0),
      child: ComputedParticle(
        renderer: (canvas, particle) {
          final progress = particle.progress;
          final opacity = (1.0 - progress).clamp(0.0, 1.0);
          final radius = 3.0 + progress * 5.0;
          final paint = Paint()
            ..color = (random.nextDouble() > 0.3
                ? const Color(0xFF00E5FF)
                : const Color(0xFFFF5722)).withOpacity(opacity * 0.8)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
          canvas.drawCircle(Offset.zero, radius, paint);
        },
      ),
    );

    game.addLater(ParticleSystemComponent(particle: particle));
  }

  void _emitLandingSparks() {
    final random = math.Random();
    final wheelRadius = size.y * 0.16;
    final wheelY = size.y - wheelRadius;

    final rearSpawn = position + Vector2(size.x * 0.25, wheelY + wheelRadius);
    final frontSpawn = position + Vector2(size.x * 0.75, wheelY + wheelRadius);

    for (int i = 0; i < 8; i++) {
      // Rear wheel spark
      final particleRear = AcceleratedParticle(
        lifespan: 0.2 + random.nextDouble() * 0.2,
        position: rearSpawn,
        speed: Vector2(
          (random.nextDouble() - 0.5) * 150 - game.currentSpeed,
          -random.nextDouble() * 80,
        ),
        acceleration: Vector2(-30, 200),
        child: ComputedParticle(
          renderer: (canvas, particle) {
            final progress = particle.progress;
            final paint = Paint()
              ..color = const Color(0xFFFF5722).withOpacity((1.0 - progress).clamp(0.0, 1.0));
            canvas.drawCircle(Offset.zero, 1.5, paint);
          },
        ),
      );
      game.addLater(ParticleSystemComponent(particle: particleRear));

      // Front wheel spark
      final particleFront = AcceleratedParticle(
        lifespan: 0.2 + random.nextDouble() * 0.2,
        position: frontSpawn,
        speed: Vector2(
          (random.nextDouble() - 0.5) * 150 - game.currentSpeed,
          -random.nextDouble() * 80,
        ),
        acceleration: Vector2(-30, 200),
        child: ComputedParticle(
          renderer: (canvas, particle) {
            final progress = particle.progress;
            final paint = Paint()
              ..color = const Color(0xFFFFC107).withOpacity((1.0 - progress).clamp(0.0, 1.0));
            canvas.drawCircle(Offset.zero, 1.5, paint);
          },
        ),
      );
      game.addLater(ParticleSystemComponent(particle: particleFront));
    }
  }

  void _emitExhaustSmoke() {
    final random = math.Random();
    final spawnPos = position + Vector2(4, size.y * 0.75);

    final particle = AcceleratedParticle(
      lifespan: 0.7 + random.nextDouble() * 0.4,
      position: spawnPos,
      speed: Vector2(
        -game.currentSpeed - 30 - random.nextDouble() * 30,
        -15 - random.nextDouble() * 20,
      ),
      acceleration: Vector2(-40, -10),
      child: ComputedParticle(
        renderer: (canvas, particle) {
          final progress = particle.progress;
          final opacity = (1.0 - progress).clamp(0.0, 1.0);
          final radius = 2.0 + progress * 7.0;
          final paint = Paint()
            ..color = const Color(0xFF616161).withOpacity(opacity * 0.35);
          canvas.drawCircle(Offset.zero, radius, paint);
        },
      ),
    );

    game.addLater(ParticleSystemComponent(particle: particle));
  }

  void _emitDustParticle() {
    final random = math.Random();
    final wheelRadius = size.y * 0.16;
    final wheelY = size.y - wheelRadius;
    final spawnPos = position + Vector2(size.x * 0.25, wheelY);

    final particle = AcceleratedParticle(
      lifespan: 0.6 + random.nextDouble() * 0.4,
      position: spawnPos,
      speed: Vector2(
        -game.currentSpeed - 20 - random.nextDouble() * 50,
        (random.nextDouble() - 0.5) * 15,
      ),
      acceleration: Vector2(-60, 0),
      child: ComputedParticle(
        renderer: (canvas, particle) {
          final progress = particle.progress;
          final opacity = (1.0 - progress).clamp(0.0, 1.0);
          final radius = (2.0 + random.nextDouble() * 3.0) * (1.0 - progress * 0.5);
          final paint = Paint()
            ..color = const Color(0xFF9E9E9E).withOpacity(opacity * 0.4);
          canvas.drawCircle(Offset.zero, radius, paint);
        },
      ),
    );

    game.addLater(ParticleSystemComponent(particle: particle));
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Draw Dynamic Ground Shadow
    final maxY = game.size.y - size.y - 20.0;
    final heightAboveGround = maxY - position.y;
    final shadowScale = (1.0 - (heightAboveGround / 250.0)).clamp(0.2, 1.0);
    final shadowOpacity = (0.4 * shadowScale).clamp(0.05, 0.4);

    final shadowPaint = Paint()
      ..color = const Color(0xFF000000).withOpacity(shadowOpacity);

    final groundY = game.size.y - 20.0 - position.y;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.x * 0.5, groundY),
        width: size.x * 0.9 * shadowScale,
        height: 6 * shadowScale,
      ),
      shadowPaint,
    );

    // Draw glowing cyan armor shield if active
    if (game.stateNotifier.shieldLevel > 0) {
      final shieldPaint = Paint()
        ..color = const Color(0xFF00E5FF).withOpacity(0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawCircle(
        Offset(size.x * 0.5, size.y * 0.5),
        size.x * 0.6,
        shieldPaint,
      );

      final shieldGlow = Paint()
        ..color = const Color(0xFF00E5FF).withOpacity(0.1);
      canvas.drawCircle(
        Offset(size.x * 0.5, size.y * 0.5),
        size.x * 0.6,
        shieldGlow,
      );
    }

    // Draw Kpangolo Bumper visual guard rails at front of the vehicle
    if (game.stateNotifier.shieldLevel > 0) {
      final bumperPaint = Paint()
        ..color = const Color(0xFF795548) // rusty iron color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;
      final jointPaint = Paint()..color = const Color(0xFF3E2723);

      // Draw horizontal bar on right edge (front of the bus/vehicle)
      canvas.drawLine(Offset(size.x, size.y * 0.3), Offset(size.x + 6, size.y * 0.3), bumperPaint);
      canvas.drawLine(Offset(size.x, size.y * 0.7), Offset(size.x + 6, size.y * 0.7), bumperPaint);
      canvas.drawLine(Offset(size.x + 6, size.y * 0.2), Offset(size.x + 6, size.y * 0.8), bumperPaint);
      canvas.drawCircle(Offset(size.x + 6, size.y * 0.2), 2.0, jointPaint);
      canvas.drawCircle(Offset(size.x + 6, size.y * 0.8), 2.0, jointPaint);
    }

    // Draw flashing police siren if active
    if (game.stateNotifier.isEscortActive) {
      final isRed = (_waveTime * 8.0).floor() % 2 == 0;
      final sirenPaint = Paint()
        ..color = isRed ? const Color(0xFFFF1744) : const Color(0xFF2979FF);
      
      // Draw siren base
      final basePaint = Paint()..color = const Color(0xFF37474F);
      canvas.drawRect(Rect.fromLTWH(size.x * 0.4, -4, size.x * 0.2, 4), basePaint);
      
      // Draw flashing dome
      canvas.drawCircle(Offset(size.x * 0.5, -4), size.x * 0.08, sirenPaint);
      
      // Add neon glow
      final glowPaint = Paint()
        ..color = (isRed ? const Color(0xFFFF1744) : const Color(0xFF2979FF)).withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawCircle(Offset(size.x * 0.5, -4), size.x * 0.25, glowPaint);
    }

    // Draw glowing neon turbo outline if active
    if (isTurbo) {
      final turboOutlinePaint = Paint()
        ..color = const Color(0xFF00E5FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-4, -4, size.x + 8, size.y + 8),
          const Radius.circular(8),
        ),
        turboOutlinePaint,
      );

      final turboOutlineInner = Paint()
        ..color = const Color(0xFFE040FB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-2, -2, size.x + 4, size.y + 4),
          const Radius.circular(6),
        ),
        turboOutlineInner,
      );
    }

    final selectedSkin = game.stateNotifier.selectedSkin;
    final vehicle = game.stateNotifier.selectedVehicle;
    final score = game.stateNotifier.score;
    final painter = DanfoBusPainter(
      selectedSkin: selectedSkin,
      vehicle: vehicle,
      score: score,
    );
    painter.paint(canvas, size.toSize());
  }

  void _triggerNearMiss(ObstacleComponent obstacle) {
    game.stateNotifier.collectNearMissBonus();
    _emitNearMissSparks(obstacle);

    final commentaryOptions = [
      'CLOSE SHAVE +3!',
      'OMO SEE STEERING!',
      'EXPERT DRIVER!',
      'YOU SABI DRIVE!',
      'SHARP DRIVER!',
    ];
    final randomText = commentaryOptions[math.Random().nextInt(commentaryOptions.length)];

    final spokenCommentary = [
      "Omo see steering!",
      "Expert driver!",
      "You sabi drive!"
    ];
    if (math.Random().nextDouble() < 0.6) {
      final speakText = spokenCommentary[math.Random().nextInt(spokenCommentary.length)];
      AudioSynth.speak(speakText);
    }

    final style = TextStyle(
      fontSize: 13.0,
      fontWeight: FontWeight.w900,
      color: const Color(0xFFFFD700), // Gold
      shadows: [
        Shadow(
          blurRadius: 4.0,
          color: Colors.black,
          offset: const Offset(1.5, 1.5),
        )
      ],
    );

    final popup = FloatingTextComponent(
      text: randomText,
      position: Vector2(position.x + size.x / 2, position.y - 12),
      style: style,
      velocity: Vector2(0, -70),
      duration: 1.4,
    );
    game.addLater(popup);
  }

  void _emitNearMissSparks(ObstacleComponent obstacle) {
    final random = math.Random();
    final spawnX = position.x + size.x / 2;
    final spawnY = (position.y + size.y + obstacle.position.y) / 2;

    for (int i = 0; i < 12; i++) {
      final particle = AcceleratedParticle(
        lifespan: 0.25 + random.nextDouble() * 0.25,
        position: Vector2(spawnX, spawnY),
        speed: Vector2(
          (random.nextDouble() - 0.5) * 200 - game.currentSpeed * 0.5,
          (random.nextDouble() - 0.5) * 150,
        ),
        acceleration: Vector2(-50, 100),
        child: ComputedParticle(
          renderer: (canvas, particle) {
            final progress = particle.progress;
            final paint = Paint()
              ..color = const Color(0xFFFFD700).withOpacity((1.0 - progress).clamp(0.0, 1.0));
            canvas.drawCircle(Offset.zero, 2.0 * (1.0 - progress), paint);
          },
        ),
      );
      game.addLater(ParticleSystemComponent(particle: particle));
    }
  }
}

class DanfoBusPainter extends CustomPainter {
  final String selectedSkin;
  final String vehicle;
  final int score;

  const DanfoBusPainter({
    required this.selectedSkin,
    required this.vehicle,
    required this.score,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    if (vehicle == 'okada') {
      _paintOkada(canvas, w, h);
    } else if (vehicle == 'keke') {
      _paintKeke(canvas, w, h);
    } else if (vehicle == 'bicycle') {
      _paintBicycle(canvas, w, h);
    } else {
      _paintDanfoBus(canvas, w, h);
    }
  }

  void _paintOkada(Canvas canvas, double w, double h) {
    Color frameColor;
    if (selectedSkin == 'red') {
      frameColor = const Color(0xFFE53935);
    } else if (selectedSkin == 'blue') {
      frameColor = const Color(0xFF0D47A1);
    } else if (selectedSkin == 'green') {
      frameColor = const Color(0xFF1B5E20);
    } else {
      frameColor = const Color(0xFFF2A900);
    }

    final framePaint = Paint()
      ..color = frameColor
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    final wheelPaint = Paint()..color = const Color(0xFF222222);
    final hubPaint = Paint()..color = const Color(0xFFCCCCCC);

    // Wheels
    canvas.drawCircle(Offset(12, h - 6), 5.5, wheelPaint);
    canvas.drawCircle(Offset(12, h - 6), 2.2, hubPaint);
    canvas.drawCircle(Offset(w - 12, h - 6), 5.5, wheelPaint);
    canvas.drawCircle(Offset(w - 12, h - 6), 2.2, hubPaint);

    // Frame tubes
    final framePath = Path()
      ..moveTo(12, h - 6)
      ..lineTo(w * 0.45, h - 6)
      ..lineTo(w * 0.76, h - 18)
      ..lineTo(w - 12, h - 6)
      ..moveTo(w * 0.45, h - 6)
      ..lineTo(w * 0.4, 8)
      ..lineTo(12, h - 6);
    canvas.drawPath(framePath, framePaint);

    // Seat
    final seatPaint = Paint()..color = const Color(0xFF111111);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.2, 8, w * 0.35, 3),
        const Radius.circular(1),
      ),
      seatPaint,
    );

    // Handlebars
    final barPaint = Paint()
      ..color = const Color(0xFF757575)
      ..strokeWidth = 2.0;
    canvas.drawLine(Offset(w * 0.76, h - 18), Offset(w * 0.7, 4), barPaint);
    canvas.drawCircle(Offset(w * 0.7, 4), 1.5, seatPaint);

    // Stylized Rider
    final helmetPaint = Paint()..color = const Color(0xFFFF3D00);
    final jacketPaint = Paint()..color = const Color(0xFF0D47A1);
    canvas.drawCircle(Offset(w * 0.42, 3), 3.5, helmetPaint);
    final bodyPath = Path()
      ..moveTo(w * 0.42, 6)
      ..lineTo(w * 0.65, 11)
      ..lineTo(w * 0.5, 16)
      ..lineTo(w * 0.35, 12)
      ..close();
    canvas.drawPath(bodyPath, jacketPaint);
  }

  void _paintKeke(Canvas canvas, double w, double h) {
    Color cabinColor;
    if (selectedSkin == 'red') {
      cabinColor = const Color(0xFFE53935);
    } else if (selectedSkin == 'blue') {
      cabinColor = const Color(0xFF0D47A1);
    } else if (selectedSkin == 'green') {
      cabinColor = const Color(0xFF1B5E20);
    } else {
      cabinColor = const Color(0xFFFFD700);
    }

    final cabinPaint = Paint()..color = cabinColor;
    final canopyPaint = Paint()..color = const Color(0xFF151515);
    final wheelPaint = Paint()..color = const Color(0xFF222222);
    final glassPaint = Paint()..color = const Color(0xCC00E5FF);

    canvas.drawCircle(Offset(16, h - 6), 5.5, wheelPaint);
    canvas.drawCircle(Offset(w - 16, h - 6), 5.5, wheelPaint);

    final cabinPath = Path()
      ..moveTo(6, h - 12)
      ..lineTo(6, h * 0.4)
      ..lineTo(w - 18, h * 0.4)
      ..lineTo(w - 6, h - 12)
      ..lineTo(w - 18, h - 6)
      ..lineTo(16, h - 6)
      ..close();
    canvas.drawPath(cabinPath, cabinPaint);

    final canopyPath = Path()
      ..moveTo(6, h * 0.4)
      ..quadraticBezierTo(w * 0.3, 4, w - 18, h * 0.4)
      ..close();
    canvas.drawPath(canopyPath, canopyPaint);

    final glassPath = Path()
      ..moveTo(w - 18, h * 0.4)
      ..lineTo(w - 8, h * 0.7)
      ..lineTo(w - 16, h * 0.7)
      ..close();
    canvas.drawPath(glassPath, glassPaint);

    _drawText(canvas, Size(w, h), 'KEKE', Colors.black);
  }

  void _paintBicycle(Canvas canvas, double w, double h) {
    Color frameColor;
    if (selectedSkin == 'red') {
      frameColor = const Color(0xFFE53935);
    } else if (selectedSkin == 'blue') {
      frameColor = const Color(0xFF0D47A1);
    } else if (selectedSkin == 'green') {
      frameColor = const Color(0xFF1B5E20);
    } else {
      frameColor = const Color(0xFF424242);
    }

    final framePaint = Paint()
      ..color = frameColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    
    final wheelPaint = Paint()
      ..color = const Color(0xFF222222)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final cratePaint = Paint()..color = const Color(0xFF8D6E63);

    canvas.drawCircle(Offset(10, h - 5), 5.0, wheelPaint);
    canvas.drawCircle(Offset(w - 10, h - 5), 5.0, wheelPaint);
    
    final spokePaint = Paint()..color = const Color(0xFF9E9E9E)..strokeWidth = 0.5;
    for (double i = 0; i < 4; i++) {
      final angle = i * math.pi / 4;
      final dx = math.cos(angle) * 5.0;
      final dy = math.sin(angle) * 5.0;
      canvas.drawLine(Offset(10 - dx, h - 5 - dy), Offset(10 + dx, h - 5 + dy), spokePaint);
      canvas.drawLine(Offset(w - 10 - dx, h - 5 - dy), Offset(w - 10 + dx, h - 5 + dy), spokePaint);
    }

    final framePath = Path()
      ..moveTo(10, h - 5)
      ..lineTo(w * 0.45, h - 5)
      ..lineTo(w - 10, h - 5)
      ..moveTo(w * 0.45, h - 5)
      ..lineTo(w * 0.4, 6)
      ..lineTo(10, h - 5)
      ..moveTo(w * 0.4, 6)
      ..lineTo(w * 0.7, 6)
      ..lineTo(w - 10, h - 5);
    canvas.drawPath(framePath, framePaint);

    canvas.drawRect(Rect.fromLTWH(2, 6, 12, 10), cratePaint);
    canvas.drawLine(Offset(w * 0.7, 6), Offset(w * 0.66, 2), framePaint);
  }

  void _paintDanfoBus(Canvas canvas, double w, double h) {
    final headlightPath = Path()
      ..moveTo(w - 2, h * 0.35)
      ..lineTo(w + 160, h * 0.05)
      ..lineTo(w + 180, h + 40)
      ..lineTo(w - 2, h * 0.65)
      ..close();

    final headlightPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFFFFD700).withOpacity(0.35),
          const Color(0xFFFFD700).withOpacity(0.0),
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(w - 2, 0, 182, h + 40));

    canvas.drawPath(headlightPath, headlightPaint);

    if (selectedSkin == 'red') {
      final bodyPaint = Paint()..color = const Color(0xFFE53935);
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bodyPaint);

      final stripe1 = Paint()..color = const Color(0xFF111111);
      final stripe2 = Paint()..color = const Color(0xFFFFFFFF);
      canvas.drawRect(Rect.fromLTWH(0, h * 0.4, w, h * 0.08), stripe1);
      canvas.drawRect(Rect.fromLTWH(0, h * 0.48, w, h * 0.04), stripe2);
      canvas.drawRect(Rect.fromLTWH(0, h * 0.52, w, h * 0.08), stripe1);

      final windowPaint = Paint()..color = const Color(0xCC00E5FF);
      canvas.drawRect(Rect.fromLTWH(w * 0.15, h * 0.12, w * 0.28, h * 0.22), windowPaint);
      canvas.drawRect(Rect.fromLTWH(w * 0.52, h * 0.12, w * 0.32, h * 0.22), windowPaint);

      _drawText(canvas, Size(w, h), 'FAST', const Color(0xFFFFFFFF));
    } else if (selectedSkin == 'blue') {
      final bodyPaint = Paint()..color = const Color(0xFF0D47A1);
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bodyPaint);

      final goldStripe = Paint()..color = const Color(0xFFFFD700);
      canvas.drawRect(Rect.fromLTWH(0, h * 0.48, w, h * 0.06), goldStripe);

      final windowPaint = Paint()..color = const Color(0xCCE3F2FD);
      canvas.drawRect(Rect.fromLTWH(w * 0.12, h * 0.58, w * 0.18, h * 0.18), windowPaint);
      canvas.drawRect(Rect.fromLTWH(w * 0.36, h * 0.58, w * 0.18, h * 0.18), windowPaint);
      canvas.drawRect(Rect.fromLTWH(w * 0.60, h * 0.58, w * 0.18, h * 0.18), windowPaint);

      canvas.drawRect(Rect.fromLTWH(w * 0.12, h * 0.12, w * 0.18, h * 0.22), windowPaint);
      canvas.drawRect(Rect.fromLTWH(w * 0.36, h * 0.12, w * 0.18, h * 0.22), windowPaint);
      canvas.drawRect(Rect.fromLTWH(w * 0.60, h * 0.12, w * 0.18, h * 0.22), windowPaint);

      _drawText(canvas, Size(w, h), 'LUXURY', const Color(0xFFFFD700));
    } else if (selectedSkin == 'green') {
      final bodyPaint = Paint()..color = const Color(0xFF1B5E20);
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bodyPaint);

      final stripePaint = Paint()..color = const Color(0xFFFFFFFF);
      canvas.drawRect(Rect.fromLTWH(0, h * 0.42, w, h * 0.1), stripePaint);
      canvas.drawRect(Rect.fromLTWH(0, h * 0.6, w, h * 0.05), stripePaint);

      final windowPaint = Paint()..color = const Color(0xCCECEFF1);
      canvas.drawRect(Rect.fromLTWH(w * 0.12, h * 0.12, w * 0.3, h * 0.25), windowPaint);
      canvas.drawRect(Rect.fromLTWH(w * 0.55, h * 0.12, w * 0.3, h * 0.25), windowPaint);

      _drawText(canvas, Size(w, h), 'EXPRESS', const Color(0xFFFFFFFF));
    } else {
      final bodyPaint = Paint()..color = const Color(0xFFF2A900);
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bodyPaint);

      final stripePaint = Paint()..color = const Color(0xFF111111);
      canvas.drawRect(Rect.fromLTWH(0, h * 0.45, w, h * 0.1), stripePaint);
      canvas.drawRect(Rect.fromLTWH(0, h * 0.62, w, h * 0.1), stripePaint);

      final windowPaint = Paint()..color = const Color(0xCCB3E5FC);
      canvas.drawRect(Rect.fromLTWH(w * 0.12, h * 0.12, w * 0.3, h * 0.25), windowPaint);
      canvas.drawRect(Rect.fromLTWH(w * 0.55, h * 0.12, w * 0.3, h * 0.25), windowPaint);

      _drawText(canvas, Size(w, h), 'DANFO', const Color(0xFF111111));
    }

    // Wheels
    final wheelPaint = Paint()..color = const Color(0xFF222222);
    final hubPaint = Paint()..color = const Color(0xFFCCCCCC);
    final wheelRadius = h * 0.16;
    final wheelY = h - wheelRadius;

    canvas.drawCircle(Offset(w * 0.25, wheelY), wheelRadius, wheelPaint);
    canvas.drawCircle(Offset(w * 0.25, wheelY), wheelRadius * 0.4, hubPaint);
    canvas.drawCircle(Offset(w * 0.75, wheelY), wheelRadius, wheelPaint);
    canvas.drawCircle(Offset(w * 0.75, wheelY), wheelRadius * 0.4, hubPaint);
  }

  void _drawText(Canvas canvas, Size size, String text, Color color) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w900,
          fontSize: size.width * 0.1,
          letterSpacing: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        size.width * 0.48 - textPainter.width / 2,
        size.height * 0.72,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant DanfoBusPainter oldDelegate) =>
      oldDelegate.selectedSkin != selectedSkin ||
      oldDelegate.vehicle != vehicle ||
      oldDelegate.score != score;
}
