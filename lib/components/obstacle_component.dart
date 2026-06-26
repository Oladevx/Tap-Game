import 'dart:math';
import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart' show CustomPainter, Size;
import '../game/tap_escape_game.dart';

enum ObstacleType { pothole, danfo, lastma, okada }

class ObstacleComponent extends PositionComponent
    with HasGameReference<TapEscapeGame>, CollisionCallbacks {
  final ObstacleType type;
  bool isPendingRemoval = false;
  double baseY = 0.0;
  double bounceTime = 0.0;
  bool nearMissProcessed = false;

  ObstacleComponent({required this.type}) : super();

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Assign sizes depending on obstacle type and add lenient inset hitboxes
    switch (type) {
      case ObstacleType.pothole:
        size = Vector2(60, 18);
        await add(RectangleHitbox(
          position: Vector2(10, 4),
          size: Vector2(size.x - 20, size.y - 4),
        ));
        break;
      case ObstacleType.danfo:
        size = Vector2(80, 42);
        await add(RectangleHitbox(
          position: Vector2(8, 4),
          size: Vector2(size.x - 16, size.y - 8),
        ));
        break;
      case ObstacleType.lastma:
        size = Vector2(30, 75);
        await add(RectangleHitbox(
          position: Vector2(6, 8),
          size: Vector2(size.x - 12, size.y - 8),
        ));
        break;
      case ObstacleType.okada:
        size = Vector2(50, 36);
        await add(RectangleHitbox(
          position: Vector2(6, 4),
          size: Vector2(size.x - 12, size.y - 8),
        ));
        break;
    }
  }

  @override
  void onMount() {
    super.onMount();
    if (game.stateNotifier.score >= 6000) {
      final random = Random();
      baseY = 40.0 + random.nextDouble() * 180.0;
    } else {
      baseY = game.size.y - size.y - 20.0;
    }
    position = Vector2(
      game.size.x,
      baseY,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Scroll from right to left (Okada moves 40% faster)
    final speedMultiplier = type == ObstacleType.okada ? 1.4 : 1.0;
    position.x -= game.currentSpeed * speedMultiplier * dt;

    if (type == ObstacleType.okada) {
      bounceTime += dt * 10.0;
      position.y = baseY + (sin(bounceTime) * 6.0);
    }

    // Despawn once completely off the left edge of the screen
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
    final score = game.stateNotifier.score;

    if (score >= 6000) {
      _renderAirObstacle(canvas, w, h, score);
      return;
    }

    switch (type) {
      case ObstacleType.pothole:
        const painter = PotholePainter();
        painter.paint(canvas, size.toSize());
        break;

      case ObstacleType.danfo:
        // An oncoming Red/Orange mini-bus
        final bodyPaint = Paint()..color = const Color(0xFFD84315);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(0, 0, size.x, size.y - 6),
            const Radius.circular(5),
          ),
          bodyPaint,
        );

        // White stripe
        final stripePaint = Paint()..color = const Color(0xFFEEEEEE);
        canvas.drawRect(
          Rect.fromLTWH(0, (size.y - 6) * 0.45, size.x, (size.y - 6) * 0.1),
          stripePaint,
        );

        // Dark windows
        final windowPaint = Paint()..color = const Color(0xCC263238);
        canvas.drawRect(
          Rect.fromLTWH(size.x * 0.1, (size.y - 6) * 0.15, size.x * 0.2, (size.y - 6) * 0.25),
          windowPaint,
        );
        canvas.drawRect(
          Rect.fromLTWH(size.x * 0.4, (size.y - 6) * 0.15, size.x * 0.2, (size.y - 6) * 0.25),
          windowPaint,
        );
        canvas.drawRect(
          Rect.fromLTWH(size.x * 0.7, (size.y - 6) * 0.15, size.x * 0.2, (size.y - 6) * 0.25),
          windowPaint,
        );

        // Wheels
        final wheelPaint = Paint()..color = const Color(0xFF222222);
        final hubPaint = Paint()..color = const Color(0xFFCCCCCC);
        final wheelRadius = size.y * 0.16;
        final wheelY = size.y - wheelRadius;

        canvas.drawCircle(Offset(size.x * 0.25, wheelY), wheelRadius, wheelPaint);
        canvas.drawCircle(Offset(size.x * 0.25, wheelY), wheelRadius * 0.4, hubPaint);
        canvas.drawCircle(Offset(size.x * 0.75, wheelY), wheelRadius, wheelPaint);
        canvas.drawCircle(Offset(size.x * 0.75, wheelY), wheelRadius * 0.4, hubPaint);
        break;

      case ObstacleType.lastma:
        // A realistic standing LASTMA officer with full body detail
        final double w = size.x;
        final double h = size.y;

        // === LEGS & BOOTS ===
        // Left leg (dark navy trousers)
        final legPaint = Paint()..color = const Color(0xFF1A1A2E);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.15, h * 0.58, w * 0.28, h * 0.32),
            const Radius.circular(2),
          ),
          legPaint,
        );
        // Right leg
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.57, h * 0.58, w * 0.28, h * 0.32),
            const Radius.circular(2),
          ),
          legPaint,
        );
        // Left boot (black)
        final bootPaint = Paint()..color = const Color(0xFF0A0A0A);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.12, h * 0.88, w * 0.34, h * 0.12),
            const Radius.circular(3),
          ),
          bootPaint,
        );
        // Right boot
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.54, h * 0.88, w * 0.34, h * 0.12),
            const Radius.circular(3),
          ),
          bootPaint,
        );

        // === TORSO / SHIRT ===
        // Yellow-green LASTMA uniform shirt
        final shirtPaint = Paint()..color = const Color(0xFFCDDC39);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.08, h * 0.22, w * 0.84, h * 0.38),
            const Radius.circular(4),
          ),
          shirtPaint,
        );

        // === REFLECTIVE VEST ===
        // Orange reflective vest body
        final vestPaint = Paint()..color = const Color(0xFFFF6D00);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.12, h * 0.24, w * 0.76, h * 0.34),
            const Radius.circular(3),
          ),
          vestPaint,
        );
        // Silver reflective stripes on vest (2 horizontal)
        final stripePaint = Paint()..color = const Color(0xFFE0E0E0);
        canvas.drawRect(
          Rect.fromLTWH(w * 0.12, h * 0.32, w * 0.76, h * 0.025),
          stripePaint,
        );
        canvas.drawRect(
          Rect.fromLTWH(w * 0.12, h * 0.42, w * 0.76, h * 0.025),
          stripePaint,
        );
        // Vertical silver stripe (shoulder to waist)
        canvas.drawRect(
          Rect.fromLTWH(w * 0.46, h * 0.24, w * 0.08, h * 0.34),
          stripePaint,
        );

        // === ARMS ===
        final skinPaint = Paint()..color = const Color(0xFF6D4C31);
        // Left arm (hanging down)
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * -0.05, h * 0.24, w * 0.2, h * 0.28),
            const Radius.circular(4),
          ),
          shirtPaint,
        );
        // Left hand
        canvas.drawCircle(Offset(w * 0.05, h * 0.53), w * 0.1, skinPaint);

        // Right arm (raised up holding whistle)
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.82, h * 0.12, w * 0.2, h * 0.22),
            const Radius.circular(4),
          ),
          shirtPaint,
        );
        // Right hand near face (holding whistle)
        canvas.drawCircle(Offset(w * 0.88, h * 0.13), w * 0.1, skinPaint);
        // Whistle (small silver circle near mouth)
        final whistlePaint = Paint()..color = const Color(0xFFC0C0C0);
        canvas.drawCircle(Offset(w * 0.78, h * 0.13), w * 0.06, whistlePaint);

        // === NECK ===
        canvas.drawRect(
          Rect.fromLTWH(w * 0.38, h * 0.16, w * 0.24, h * 0.08),
          skinPaint,
        );

        // === HEAD ===
        // Face (round, dark brown)
        canvas.drawCircle(Offset(w * 0.5, h * 0.11), w * 0.32, skinPaint);
        
        // Eyes (white ovals with dark pupils)
        final eyeWhitePaint = Paint()..color = const Color(0xFFF5F5F5);
        final pupilPaint = Paint()..color = const Color(0xFF1A1A1A);
        // Left eye
        canvas.drawOval(
          Rect.fromCenter(center: Offset(w * 0.38, h * 0.10), width: w * 0.14, height: h * 0.03),
          eyeWhitePaint,
        );
        canvas.drawCircle(Offset(w * 0.38, h * 0.10), w * 0.04, pupilPaint);
        // Right eye
        canvas.drawOval(
          Rect.fromCenter(center: Offset(w * 0.62, h * 0.10), width: w * 0.14, height: h * 0.03),
          eyeWhitePaint,
        );
        canvas.drawCircle(Offset(w * 0.62, h * 0.10), w * 0.04, pupilPaint);
        
        // Mouth (small dark line)
        final mouthPaint = Paint()
          ..color = const Color(0xFF3E2723)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;
        canvas.drawLine(
          Offset(w * 0.4, h * 0.145),
          Offset(w * 0.6, h * 0.145),
          mouthPaint,
        );

        // === CAP / BERET ===
        // LASTMA green beret
        final capPaint = Paint()..color = const Color(0xFF2E7D32);
        final capPath = Path()
          ..moveTo(w * 0.15, h * 0.06)
          ..quadraticBezierTo(w * 0.5, h * -0.03, w * 0.85, h * 0.06)
          ..lineTo(w * 0.8, h * 0.08)
          ..quadraticBezierTo(w * 0.5, h * 0.02, w * 0.2, h * 0.08)
          ..close();
        canvas.drawPath(capPath, capPaint);
        // Cap brim
        final brimPaint = Paint()..color = const Color(0xFF1B5E20);
        canvas.drawRect(
          Rect.fromLTWH(w * 0.12, h * 0.06, w * 0.76, h * 0.025),
          brimPaint,
        );

        // === BADGE (on vest) ===
        final badgePaint = Paint()..color = const Color(0xFFFFD700);
        canvas.drawCircle(Offset(w * 0.3, h * 0.37), w * 0.08, badgePaint);
        // "L" text on badge
        final badgeTextPaint = Paint()
          ..color = const Color(0xFF1A1A1A)
          ..strokeWidth = 1.2
          ..style = PaintingStyle.stroke;
        canvas.drawLine(
          Offset(w * 0.27, h * 0.355),
          Offset(w * 0.27, h * 0.385),
          badgeTextPaint,
        );
        canvas.drawLine(
          Offset(w * 0.27, h * 0.385),
          Offset(w * 0.33, h * 0.385),
          badgeTextPaint,
        );
        break;

      case ObstacleType.okada:
        final double w = size.x;
        final double h = size.y;
        
        // Bike body (red)
        final bodyPaint = Paint()..color = const Color(0xFFEF5350);
        canvas.drawRect(Rect.fromLTWH(w * 0.2, h * 0.4, w * 0.6, h * 0.3), bodyPaint);
        
        // Tires (black)
        final wheelPaint = Paint()..color = const Color(0xFF222222);
        final hubPaint = Paint()..color = const Color(0xFFCCCCCC);
        final wheelRadius = h * 0.2;
        canvas.drawCircle(Offset(w * 0.3, h * 0.8), wheelRadius, wheelPaint);
        canvas.drawCircle(Offset(w * 0.3, h * 0.8), wheelRadius * 0.4, hubPaint);
        canvas.drawCircle(Offset(w * 0.7, h * 0.8), wheelRadius, wheelPaint);
        canvas.drawCircle(Offset(w * 0.7, h * 0.8), wheelRadius * 0.4, hubPaint);
        
        // Driver head and torso (shirt + skin)
        final skinPaint = Paint()..color = const Color(0xFF5D4037);
        final shirtPaint = Paint()..color = const Color(0xFF1E88E5);
        canvas.drawRect(Rect.fromLTWH(w * 0.35, h * 0.2, w * 0.25, h * 0.25), shirtPaint);
        canvas.drawCircle(Offset(w * 0.48, h * 0.12), w * 0.12, skinPaint);
        break;
    }
  }

  void _renderAirObstacle(Canvas canvas, double w, double h, int score) {
    final isSpace = score >= 7500;
    
    if (isSpace) {
      switch (type) {
        case ObstacleType.pothole:
          final bodyPaint = Paint()..color = const Color(0xFF90A4AE);
          final panelPaint = Paint()..color = const Color(0xFF1565C0);
          final lightPaint = Paint()..color = const Color(0xFF00E5FF);
          canvas.drawRect(Rect.fromLTWH(0, h * 0.4, w * 0.35, h * 0.2), panelPaint);
          canvas.drawRect(Rect.fromLTWH(w * 0.65, h * 0.4, w * 0.35, h * 0.2), panelPaint);
          canvas.drawRect(Rect.fromLTWH(w * 0.3, h * 0.45, w * 0.4, h * 0.1), bodyPaint);
          canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.18, bodyPaint);
          final isFlashing = (bounceTime * 6.0).floor() % 2 == 0;
          if (isFlashing) {
            canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.06, lightPaint);
          }
          break;
        case ObstacleType.danfo:
          final bodyPaint = Paint()..color = const Color(0xFFCFD8DC);
          final windowPaint = Paint()..color = const Color(0xFF00E5FF);
          final firePaint = Paint()..color = const Color(0xFFFF3D00);
          final flamePath = Path()
            ..moveTo(w - 6, h * 0.35)
            ..lineTo(w + 12, h * 0.5)
            ..lineTo(w - 6, h * 0.65)
            ..close();
          canvas.drawPath(flamePath, firePaint);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(0, h * 0.15, w - 8, h * 0.7),
              const Radius.circular(6),
            ),
            bodyPaint,
          );
          canvas.drawCircle(Offset(w * 0.3, h * 0.5), h * 0.18, windowPaint);
          break;
        case ObstacleType.lastma:
          final scrapPaint = Paint()..color = const Color(0xFF546E7A)..style = PaintingStyle.stroke..strokeWidth = 2.0;
          final fillPaint = Paint()..color = const Color(0xFF37474F);
          final scrapPath = Path()
            ..moveTo(w * 0.2, h * 0.2)
            ..lineTo(w * 0.8, h * 0.1)
            ..lineTo(w * 0.9, h * 0.6)
            ..lineTo(w * 0.5, h * 0.9)
            ..lineTo(w * 0.1, h * 0.7)
            ..close();
          canvas.drawPath(scrapPath, fillPaint);
          canvas.drawPath(scrapPath, scrapPaint);
          canvas.drawLine(Offset(w * 0.2, h * 0.2), Offset(w * 0.9, h * 0.6), scrapPaint);
          canvas.drawLine(Offset(w * 0.8, h * 0.1), Offset(w * 0.1, h * 0.7), scrapPaint);
          break;
        case ObstacleType.okada:
          if (w <= 0 || h <= 0) break;
          final center = Offset(w * 0.3, h * 0.5);
          final firePaint = Paint()
            ..shader = Gradient.linear(
              Offset(w * 0.3, h * 0.5),
              Offset(w, h * 0.5),
              [const Color(0xFFFF9100), const Color(0xFFFF3D00).withOpacity(0.0)],
            );
          
          final tailPath = Path()
            ..moveTo(w * 0.3, h * 0.2)
            ..lineTo(w, h * 0.5)
            ..lineTo(w * 0.3, h * 0.8)
            ..close();
          canvas.drawPath(tailPath, firePaint);
          
          final meteorPaint = Paint()..color = const Color(0xFF5D4037);
          canvas.drawCircle(center, w * 0.25, meteorPaint);
          final craterPaint = Paint()..color = const Color(0xFF3E2723);
          canvas.drawCircle(Offset(w * 0.22, h * 0.4), w * 0.06, craterPaint);
          canvas.drawCircle(Offset(w * 0.38, h * 0.55), w * 0.08, craterPaint);
          break;
      }
    } else {
      switch (type) {
        case ObstacleType.pothole:
          final cloudPaint = Paint()..color = const Color(0xFFECEFF1);
          final cloudShadow = Paint()..color = const Color(0xFFB0BEC5);
          canvas.drawCircle(Offset(w * 0.3, h * 0.6), h * 0.35, cloudShadow);
          canvas.drawCircle(Offset(w * 0.7, h * 0.6), h * 0.35, cloudShadow);
          canvas.drawCircle(Offset(w * 0.5, h * 0.45), h * 0.45, cloudShadow);
          
          canvas.drawCircle(Offset(w * 0.3, h * 0.5), h * 0.35, cloudPaint);
          canvas.drawCircle(Offset(w * 0.7, h * 0.5), h * 0.35, cloudPaint);
          canvas.drawCircle(Offset(w * 0.5, h * 0.35), h * 0.45, cloudPaint);
          break;
        case ObstacleType.danfo:
          final planePaint = Paint()..color = const Color(0xFFCFD8DC);
          final glassPaint = Paint()..color = const Color(0xCC00E5FF);
          canvas.drawRRect(
            RRect.fromRectAndRadius(Rect.fromLTWH(0, h * 0.3, w, h * 0.4), const Radius.circular(4)),
            planePaint,
          );
          final wingPaint = Paint()..color = const Color(0xFF90A4AE);
          canvas.drawRect(Rect.fromLTWH(w * 0.4, h * 0.1, w * 0.2, h * 0.8), wingPaint);
          canvas.drawRect(Rect.fromLTWH(w * 0.1, h * 0.35, w * 0.15, h * 0.2), glassPaint);
          break;
        case ObstacleType.lastma:
          final birdPaint = Paint()..color = const Color(0xFF263238)..style = PaintingStyle.fill;
          final wingFlap = sin(bounceTime * 8.0) * h * 0.45;
          final birdPath = Path()
            ..moveTo(w * 0.1, h * 0.5)
            ..lineTo(w * 0.4, h * 0.5 + wingFlap)
            ..lineTo(w * 0.45, h * 0.5)
            ..lineTo(w * 0.8, h * 0.5 - wingFlap)
            ..lineTo(w * 0.7, h * 0.6)
            ..close();
          canvas.drawPath(birdPath, birdPaint);
          break;
        case ObstacleType.okada:
          final framePaint = Paint()..color = const Color(0xFF212121)..strokeWidth = 3.0..style = PaintingStyle.stroke;
          final propPaint = Paint()..color = const Color(0xFF757575)..strokeWidth = 1.5;
          canvas.drawLine(Offset(0, 0), Offset(w, h), framePaint);
          canvas.drawLine(Offset(0, h), Offset(w, 0), framePaint);
          final propWobble = sin(bounceTime * 25.0) * w * 0.15;
          canvas.drawLine(Offset(-propWobble, 0), Offset(propWobble, 0), propPaint);
          canvas.drawLine(Offset(w - propWobble, 0), Offset(w + propWobble, 0), propPaint);
          canvas.drawLine(Offset(-propWobble, h), Offset(propWobble, h), propPaint);
          canvas.drawLine(Offset(w - propWobble, h), Offset(w + propWobble, h), propPaint);
          final centerPaint = Paint()..color = const Color(0xFFE53935);
          canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.18, centerPaint);
          break;
      }
    }
  }
}

class PotholePainter extends CustomPainter {
  const PotholePainter();

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw cracked lines radiating outward
    final crackPaint = Paint()
      ..color = const Color(0xFF111111)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final double cx = size.width * 0.5;
    final double cy = size.height * 0.5;

    // Draw some radiating jagged cracks
    final crackPath = Path()
      ..moveTo(cx - size.width * 0.4, cy - size.height * 0.2)
      ..lineTo(cx - size.width * 0.7, cy - size.height * 0.6)
      ..lineTo(cx - size.width * 0.9, cy - size.height * 0.5)
      
      ..moveTo(cx + size.width * 0.4, cy + size.height * 0.2)
      ..lineTo(cx + size.width * 0.7, cy + size.height * 0.5)
      ..lineTo(cx + size.width * 0.8, cy + size.height * 0.8)

      ..moveTo(cx - size.width * 0.2, cy + size.height * 0.3)
      ..lineTo(cx - size.width * 0.4, cy + size.height * 0.7)
      
      ..moveTo(cx + size.width * 0.3, cy - size.height * 0.3)
      ..lineTo(cx + size.width * 0.6, cy - size.height * 0.7);
    
    canvas.drawPath(crackPath, crackPaint);

    // 2. Jagged outer pavement edge
    final rimPaint = Paint()..color = const Color(0xFF333333);
    final rimPath = Path()
      ..moveTo(0, size.height * 0.5)
      ..lineTo(size.width * 0.2, size.height * 0.1)
      ..lineTo(size.width * 0.5, size.height * 0.0)
      ..lineTo(size.width * 0.8, size.height * 0.15)
      ..lineTo(size.width, size.height * 0.5)
      ..lineTo(size.width * 0.75, size.height * 0.9)
      ..lineTo(size.width * 0.4, size.height * 1.0)
      ..lineTo(size.width * 0.15, size.height * 0.8)
      ..close();
    canvas.drawPath(rimPath, rimPaint);

    // 3. Muddy/deep dark water puddle inside
    final puddlePaint = Paint()..color = const Color(0xFF1E140A);
    final puddlePath = Path()
      ..moveTo(size.width * 0.08, size.height * 0.5)
      ..lineTo(size.width * 0.22, size.height * 0.2)
      ..lineTo(size.width * 0.5, size.height * 0.12)
      ..lineTo(size.width * 0.78, size.height * 0.25)
      ..lineTo(size.width * 0.92, size.height * 0.5)
      ..lineTo(size.width * 0.72, size.height * 0.8)
      ..lineTo(size.width * 0.45, size.height * 0.88)
      ..lineTo(size.width * 0.22, size.height * 0.75)
      ..close();
    canvas.drawPath(puddlePath, puddlePaint);

    // 4. Subtle reflection/depth highlight in the puddle
    final highlightPaint = Paint()
      ..color = const Color(0x33FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawOval(
      Rect.fromLTWH(size.width * 0.2, size.height * 0.2, size.width * 0.4, size.height * 0.3),
      highlightPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
