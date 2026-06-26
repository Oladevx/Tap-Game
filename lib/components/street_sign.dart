import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flutter/material.dart' show TextStyle, TextSpan, TextPainter, TextDirection, FontWeight;
import '../game/tap_escape_game.dart';

class StreetSignComponent extends PositionComponent with HasGameReference<TapEscapeGame> {
  final String text;
  bool isPendingRemoval = false;

  // Sign size: 60 width, 70 height
  static final Vector2 signSize = Vector2(65, 70);

  StreetSignComponent({required this.text}) : super(size: signSize);

  @override
  void onMount() {
    super.onMount();
    // Spawn at the right edge of the screen, anchored to the concrete sidewalk top
    position = Vector2(
      game.size.x,
      game.size.y - 142.0 - size.y,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (game.stateNotifier.isGameOver) return;

    // Scroll at the exact speed of the road/sidewalk
    position.x -= game.currentSpeed * dt;

    // Cleanup when off-screen
    if (position.x + size.x < 0 && !isPendingRemoval) {
      isPendingRemoval = true;
      game.removeLater(this);
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // 1. Draw metal pole (charcoal/grey)
    final polePaint = Paint()..color = const Color(0xFF757575);
    final poleRect = Rect.fromLTWH(size.x * 0.5 - 2, 24, 4, size.y - 24);
    canvas.drawRect(poleRect, polePaint);

    // Draw a small dark base outline where it mounts on the sidewalk
    final basePaint = Paint()..color = const Color(0xFF2E2E2E);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.x * 0.5, size.y),
        width: 10,
        height: 3,
      ),
      basePaint,
    );

    // 2. Draw green sign board (Lagos State green street signs style)
    final signPaint = Paint()..color = const Color(0xFF1B5E20);
    final signRect = Rect.fromLTWH(0, 0, size.x, 24);
    canvas.drawRRect(
      RRect.fromRectAndRadius(signRect, const Radius.circular(3)),
      signPaint,
    );

    // White board outline border
    final borderPaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(signRect.deflate(1.5), const Radius.circular(2)),
      borderPaint,
    );

    // 3. Render Landmark Text in centered white sans-serif
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontWeight: FontWeight.w900,
          fontSize: 7.5,
          letterSpacing: 0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        size.x * 0.5 - textPainter.width * 0.5,
        12.0 - textPainter.height * 0.5,
      ),
    );
  }
}
