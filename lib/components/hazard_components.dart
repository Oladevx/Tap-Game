import 'dart:math' as math;
import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../game/tap_escape_game.dart';
import 'player_component.dart';

class FloodComponent extends PositionComponent
    with HasGameReference<TapEscapeGame>, CollisionCallbacks {
  bool isPendingRemoval = false;
  double baseY = 0.0;
  double animationTime = 0.0;

  FloodComponent() : super(size: Vector2(120, 20));

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Allow overlaps to trigger flood effect without crashing the player
    await add(RectangleHitbox(
      position: Vector2(0, 2),
      size: Vector2(size.x, size.y - 2),
    ));
  }

  @override
  void onMount() {
    super.onMount();
    // Flood is on the road surface
    baseY = game.size.y - size.y - 20.0;
    position = Vector2(game.size.x, baseY);
  }

  @override
  void update(double dt) {
    super.update(dt);
    animationTime += dt;

    // Scroll with the map
    position.x -= game.currentSpeed * dt;

    // Remove when off screen
    if (position.x + size.x < 0 && !isPendingRemoval) {
      isPendingRemoval = true;
      game.removeLater(this);
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final double w = size.x;
    final double h = size.y;

    // Deep water mud-colored outline and blue surface waves
    final mudPaint = Paint()..color = const Color(0xFF5D4037);
    final waterPaint = Paint()..color = const Color(0xFF0288D1).withOpacity(0.85);
    final wavePaint = Paint()
      ..color = const Color(0xFFB3E5FC).withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Draw mud base
    canvas.drawRect(Rect.fromLTWH(0, h * 0.4, w, h * 0.6), mudPaint);

    // Draw main water puddle body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, w, h),
        const Radius.circular(8),
      ),
      waterPaint,
    );

    // Draw animated waves
    final wavePath = Path();
    for (double x = 0; x <= w; x += 10.0) {
      final double y = h * 0.3 + math.sin(animationTime * 5.0 + x * 0.08) * 3.0;
      if (x == 0) {
        wavePath.moveTo(x, y);
      } else {
        wavePath.lineTo(x, y);
      }
    }
    canvas.drawPath(wavePath, wavePaint);
  }
}

class CheckpointComponent extends PositionComponent
    with HasGameReference<TapEscapeGame>, CollisionCallbacks {
  bool isPendingRemoval = false;
  double baseY = 0.0;
  double lightFlashTime = 0.0;

  CheckpointComponent() : super(size: Vector2(24, 68));

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Inset hitbox to be fair
    await add(RectangleHitbox(
      position: Vector2(4, 4),
      size: Vector2(size.x - 8, size.y - 4),
    ));
  }

  @override
  void onMount() {
    super.onMount();
    baseY = game.size.y - size.y - 20.0;
    position = Vector2(game.size.x, baseY);
  }

  @override
  void update(double dt) {
    super.update(dt);
    lightFlashTime += dt;

    // Scroll with map speed
    position.x -= game.currentSpeed * dt;

    if (position.x + size.x < 0 && !isPendingRemoval) {
      isPendingRemoval = true;
      game.removeLater(this);
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final double w = size.x;
    final double h = size.y;

    final postPaint = Paint()..color = const Color(0xFF455A64);
    final polePaint = Paint()..color = const Color(0xFFFFEB3B); // Yellow
    final stripePaint = Paint()..color = const Color(0xFF111111); // Black stripes
    final groundPlatePaint = Paint()..color = const Color(0xFF37474F);

    // Base plate on ground
    canvas.drawRect(Rect.fromLTWH(0, h - 8, w, 8), groundPlatePaint);

    // Vertical metal support post (left edge of the checkpoint)
    canvas.drawRect(Rect.fromLTWH(w * 0.15, h * 0.15, w * 0.25, h * 0.75), postPaint);

    // Crossing gate pole (middle)
    final double poleTop = h * 0.28;
    final double poleHeight = h * 0.6;
    canvas.drawRect(Rect.fromLTWH(w * 0.45, poleTop, w * 0.4, poleHeight), polePaint);

    // Draw black diagonal hazard stripes on the pole
    final stripeCount = 5;
    final stripeHeight = poleHeight / stripeCount;
    for (int i = 0; i < stripeCount; i++) {
      if (i % 2 == 1) {
        canvas.drawRect(
          Rect.fromLTWH(w * 0.45, poleTop + (i * stripeHeight), w * 0.4, stripeHeight),
          stripePaint,
        );
      }
    }

    // Flashing warning light on top
    final isLightOn = (lightFlashTime * 4.0).floor() % 2 == 0;
    final lightColor = isLightOn ? const Color(0xFFFF3D00) : const Color(0xFF3E2723);
    final lightPaint = Paint()..color = lightColor;
    
    // Draw small bulb base
    canvas.drawRect(Rect.fromLTWH(w * 0.2, h * 0.08, w * 0.6, h * 0.08), postPaint);
    // Draw bulb
    canvas.drawCircle(Offset(w * 0.5, h * 0.08), w * 0.25, lightPaint);

    // Add bright orange glow if on
    if (isLightOn) {
      final glowPaint = Paint()
        ..color = const Color(0xFFFF9100).withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(Offset(w * 0.5, h * 0.08), w * 0.6, glowPaint);
    }
  }
}
