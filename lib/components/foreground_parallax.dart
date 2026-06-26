import 'dart:ui';
import 'package:flame/components.dart';
import '../game/tap_escape_game.dart';

class ForegroundParallax extends PositionComponent with HasGameReference<TapEscapeGame> {
  ForegroundParallax() : super(priority: 10);

  double _scrollOffset = 0.0;
  static const double _poleInterval = 500.0;

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size = size;
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (game.stateNotifier.isGameOver) return;

    // Scroll 50% faster than current game speed to simulate foreground close-to-camera movement
    _scrollOffset += game.currentSpeed * 1.5 * dt;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (size.x <= 0 || size.y <= 0) return;

    canvas.save();
    // Anchor to ground, do not translate vertically by cameraYOffset to keep perfect road alignment

    final double startOffset = _scrollOffset % _poleInterval;
    double currentX = -startOffset;

    final polePaint = Paint()..color = const Color(0xFF070707);
    final lightPaint = Paint()
      ..color = const Color(0xFFFFEB3B).withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    final bulbPaint = Paint()..color = const Color(0xFFFFD700);

    while (currentX < size.x + 100) {
      final double poleX = currentX;
      final double poleH = size.y * 0.95; // Tall pole extending from bottom to near top

      // 1. Draw main vertical pole (thick charcoal line)
      canvas.drawRect(
        Rect.fromLTWH(poleX, size.y - poleH, 8, poleH),
        polePaint,
      );

      // 2. Draw horizontal streetlight arm extending right
      canvas.drawRect(
        Rect.fromLTWH(poleX + 8, size.y - poleH + 10, 40, 6),
        polePaint,
      );

      // 3. Draw diagonal support brace
      final bracePath = Path()
        ..moveTo(poleX + 8, size.y - poleH + 35)
        ..lineTo(poleX + 28, size.y - poleH + 16)
        ..lineTo(poleX + 28, size.y - poleH + 22)
        ..lineTo(poleX + 8, size.y - poleH + 41)
        ..close();
      canvas.drawPath(bracePath, polePaint);

      // 4. Draw streetlight bulb and light glow
      final lightCenter = Offset(poleX + 44, size.y - poleH + 20);
      canvas.drawCircle(lightCenter, 12, lightPaint);
      canvas.drawCircle(lightCenter, 4, bulbPaint);

      currentX += _poleInterval;
    }

    canvas.restore();
  }
}
