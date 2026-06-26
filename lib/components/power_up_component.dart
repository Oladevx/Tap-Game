import 'dart:math' as math;
import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../game/tap_escape_game.dart';
import 'player_component.dart';
import '../services/audio_synth.dart';

enum PowerUpType {
  turbo,
  magnet,
  escort,
}

class PowerUpComponent extends PositionComponent
    with HasGameReference<TapEscapeGame>, CollisionCallbacks {
  final PowerUpType type;
  bool isPendingRemoval = false;
  double baseY = 0.0;
  double hoverTime = 0.0;

  PowerUpComponent({this.type = PowerUpType.turbo}) : super(size: Vector2(32, 40));

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Circle hitbox for collection
    await add(CircleHitbox(
      radius: size.x * 0.5,
      position: Vector2(0, (size.y - size.x) * 0.5),
    ));
  }

  @override
  void onMount() {
    super.onMount();
    // Spawn floating at a height: ground is game.size.y - 20, player is default height 40
    // Spawn at y between 60 and 140 pixels above the ground
    final random = math.Random();
    baseY = game.size.y - 20.0 - size.y - 60.0 - (random.nextDouble() * 80.0);
    position = Vector2(game.size.x, baseY);
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Scroll with map speed
    position.x -= game.currentSpeed * dt;

    // Gentle hover bobbing
    hoverTime += dt * 5.0;
    position.y = baseY + (math.sin(hoverTime) * 8.0);

    // Remove if off screen
    if (position.x + size.x < 0 && !isPendingRemoval) {
      isPendingRemoval = true;
      game.removeLater(this);
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (other is PlayerComponent && !isPendingRemoval) {
      isPendingRemoval = true;
      game.removeLater(this);
      
      switch (type) {
        case PowerUpType.turbo:
          other.activateTurbo();
          break;
        case PowerUpType.magnet:
          game.stateNotifier.activateMagnet(10.0);
          AudioSynth.speak("fresh"); // Plays the upgrade synthesized welcome clip
          break;
        case PowerUpType.escort:
          game.stateNotifier.activateEscort(12.0);
          AudioSynth.speak("fresh"); // Plays the upgrade synthesized welcome clip
          break;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final double w = size.x;
    final double h = size.y;

    Color themeColor;
    Color accentColor;
    switch (type) {
      case PowerUpType.turbo:
        themeColor = const Color(0xFF00E5FF); // Neon Cyan
        accentColor = const Color(0xFF00B0FF);
        break;
      case PowerUpType.magnet:
        themeColor = const Color(0xFFFFD700); // Gold
        accentColor = const Color(0xFFDAA520);
        break;
      case PowerUpType.escort:
        themeColor = const Color(0xFF2979FF); // Police Blue
        accentColor = const Color(0xFF0D47A1);
        break;
    }

    // Glowing border outer aura
    final glowPaint = Paint()
      ..color = themeColor.withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(2, 6, w - 4, h - 8),
        const Radius.circular(4),
      ),
      glowPaint,
    );

    // Canister main body paint
    final canisterPaint = Paint()..color = themeColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(4, 10, w - 8, h - 12),
        const Radius.circular(3),
      ),
      canisterPaint,
    );

    // Handle (top)
    final handlePaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    final handlePath = Path()
      ..moveTo(w * 0.3, 10)
      ..lineTo(w * 0.3, 4)
      ..lineTo(w * 0.7, 4)
      ..lineTo(w * 0.7, 10);
    canvas.drawPath(handlePath, handlePaint);

    // Cap / Spout
    final capPaint = Paint()..color = const Color(0xFFFFFFFF);
    canvas.drawRect(Rect.fromLTWH(w * 0.15, 6, w * 0.2, 4), capPaint);

    // Draw detail symbols
    final symbolPaint = Paint()
      ..color = const Color(0xFF1A1A1A)
      ..style = PaintingStyle.fill;
    
    final symbolPath = Path();
    if (type == PowerUpType.turbo) {
      // Lightning bolt
      symbolPath
        ..moveTo(w * 0.5, 14)
        ..lineTo(w * 0.35, 25)
        ..lineTo(w * 0.52, 25)
        ..lineTo(w * 0.48, 34)
        ..lineTo(w * 0.65, 22)
        ..lineTo(w * 0.48, 22)
        ..close();
    } else if (type == PowerUpType.magnet) {
      // Horseshoe Magnet
      symbolPath
        ..moveTo(w * 0.35, 15)
        ..lineTo(w * 0.35, 25)
        ..arcToPoint(Offset(w * 0.65, 25), radius: const Radius.circular(5), clockwise: false)
        ..lineTo(w * 0.65, 15)
        ..lineTo(w * 0.55, 15)
        ..lineTo(w * 0.55, 24)
        ..arcToPoint(Offset(w * 0.45, 24), radius: const Radius.circular(2), clockwise: true)
        ..lineTo(w * 0.45, 15)
        ..close();
    } else {
      // Police Badge Star
      symbolPath
        ..moveTo(w * 0.5, 13)
        ..lineTo(w * 0.58, 19)
        ..lineTo(w * 0.70, 19)
        ..lineTo(w * 0.60, 24)
        ..lineTo(w * 0.64, 32)
        ..lineTo(w * 0.5, 27)
        ..lineTo(w * 0.36, 32)
        ..lineTo(w * 0.40, 24)
        ..lineTo(w * 0.30, 19)
        ..lineTo(w * 0.42, 19)
        ..close();
    }

    canvas.drawPath(symbolPath, symbolPaint);
  }
}
