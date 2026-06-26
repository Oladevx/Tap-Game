import 'dart:math' as math;
import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart' show TextStyle, Colors;
import '../game/tap_escape_game.dart';
import 'player_component.dart';
import 'floating_text.dart';
import '../services/audio_synth.dart';

class BusStopComponent extends PositionComponent
    with HasGameReference<TapEscapeGame>, CollisionCallbacks {
  bool isPendingRemoval = false;
  double baseY = 0.0;
  final double xOffset;

  BusStopComponent({this.xOffset = 0.0}) : super(size: Vector2(36, 48)) {
    // Slightly wider for better visual spacing
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Hitbox for collection
    await add(RectangleHitbox());
  }

  @override
  void onMount() {
    super.onMount();
    baseY = game.size.y - size.y - 20.0; // Lane-ground aligned
    position = Vector2(game.size.x + xOffset, baseY);
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Scroll with map speed
    position.x -= game.currentSpeed * dt;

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

      // Play Pidgin passenger pickup voice
      AudioSynth.speak("Wole wole! Enter sharpaly!");

      // Award 1-2 passengers randomly
      final count = math.Random().nextBool() ? 1 : 2;
      for (int i = 0; i < count; i++) {
        game.stateNotifier.addPassenger();
      }

      // Add a beautiful floating text component
      final style = TextStyle(
        fontSize: 12.0,
        fontWeight: FontWeight.w900,
        color: Colors.cyanAccent,
        shadows: [
          Shadow(
            blurRadius: 3.0,
            color: Colors.black,
            offset: const Offset(1.0, 1.0),
          )
        ],
      );

      final popup = FloatingTextComponent(
        text: count == 1 ? '+1 PASSENGER!' : '+$count PASSENGERS!',
        position: Vector2(position.x + size.x / 2, position.y - 10),
        style: style,
        velocity: Vector2(0, -60),
        duration: 1.2,
      );
      game.addLater(popup);
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final double w = size.x;
    final double h = size.y;

    // 1. Concrete platform base
    final basePaint = Paint()..color = const Color(0xFF555555);
    canvas.drawRect(Rect.fromLTWH(0, h - 4, w, 4), basePaint);

    // 2. Pillars (Left and Right)
    final pillarPaint = Paint()
      ..color = const Color(0xFF888888)
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(6, 12), Offset(6, h - 4), pillarPaint);
    canvas.drawLine(Offset(w - 6, 12), Offset(w - 6, h - 4), pillarPaint);

    // 3. Back wall bench (wooden horizontal slat)
    final benchPaint = Paint()..color = const Color(0xFF8B4513);
    canvas.drawRect(Rect.fromLTWH(6, h - 16, w - 12, 4), benchPaint);

    // 4. Stylized Passengers silhouettes waiting
    final bodyPaint = Paint()..color = const Color(0xFF1E88E5);
    final headPaint = Paint()..color = const Color(0xFFFFB74D);

    // First Passenger
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(10, h - 26, 8, 10),
        const Radius.circular(2),
      ),
      bodyPaint,
    );
    canvas.drawCircle(Offset(14, h - 29), 3.5, headPaint);

    // Second Passenger
    final bodyPaint2 = Paint()..color = const Color(0xFFD81B60);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(20, h - 24, 7, 8),
        const Radius.circular(2),
      ),
      bodyPaint2,
    );
    canvas.drawCircle(Offset(23.5, h - 27), 3.0, headPaint);

    // 5. Classic Lagos Yellow-and-Black Hazard Striped Slanted Roof
    final roofHeight = 10.0;
    final roofRect = Rect.fromLTWH(0, 2, w, roofHeight);

    // Draw solid yellow background
    final roofPaint = Paint()..color = const Color(0xFFFFD700);
    canvas.drawRect(roofRect, roofPaint);

    // Draw black diagonal warning stripes
    final stripePaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    canvas.save();
    canvas.clipRect(roofRect);
    for (double x = -10; x < w + 20; x += 10) {
      canvas.drawLine(Offset(x, 2), Offset(x + 8, 2 + roofHeight), stripePaint);
    }
    canvas.restore();

    // 6. Bus Stop Sign at the top
    final signPaint = Paint()..color = const Color(0xFF333333);
    canvas.drawRect(Rect.fromLTWH(w / 2 - 12, 0, 24, 4), signPaint);
  }
}
