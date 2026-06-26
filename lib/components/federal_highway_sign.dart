import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flutter/material.dart' show TextStyle, TextSpan, TextPainter, TextDirection, FontWeight;
import '../game/tap_escape_game.dart';

class FederalHighwaySignComponent extends PositionComponent
    with HasGameReference<TapEscapeGame> {
  final String cityName;
  final String stateName;
  bool isPendingRemoval = false;

  FederalHighwaySignComponent({
    required this.cityName,
    required this.stateName,
  }) : super(size: Vector2(240, 64));

  @override
  void onMount() {
    super.onMount();
    // Spawn at top right of the screen
    position = Vector2(
      game.size.x,
      32,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (game.stateNotifier.isGameOver) return;

    // Scroll across screen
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

    Color boardColor = const Color(0xFF1B5E20); // Default Nigerian Green
    Color borderColor = const Color(0xFFFFFFFF); // White
    Color innerColor = const Color(0xFFFFD700); // Yellow
    String headerText = 'FEDERAL REPUBLIC OF NIGERIA';
    String footerText = '★ DRIVE SAFELY ★';
    Color headerColor = const Color(0xFFFFD700);
    Color footerColor = const Color(0xFFEEEEEE);

    if (cityName == 'london') {
      boardColor = const Color(0xFF003087); // British Blue
      borderColor = const Color(0xFFFFFFFF);
      innerColor = const Color(0xFFE53935); // Red inner divider line for UK flag touch
      headerText = 'UNITED KINGDOM TRANSIT';
      footerText = '★ PLEASE KEEP LEFT ★';
      headerColor = const Color(0xFFFFFFFF);
      footerColor = const Color(0xFFFFFFFF);
    } else if (cityName == 'mars') {
      boardColor = const Color(0xFF1A0A05); // Space Black-Red
      borderColor = const Color(0xFFFF5722); // Neon Orange/Red
      innerColor = const Color(0xFFFFCC80); // Light Orange
      headerText = 'INTERPLANETARY HIGHWAY AUTHORITY';
      footerText = '★ WARNING: LOW GRAVITY (0.38G) ★';
      headerColor = const Color(0xFFFF7043);
      footerColor = const Color(0xFFFFAB91);
    }

    // 1. Shadow backing
    final shadowPaint = Paint()..color = const Color(0x66000000);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(3, 3, w, h),
        const Radius.circular(6),
      ),
      shadowPaint,
    );

    // 1b. Mars Glow
    if (cityName == 'mars') {
      final glowPaint = Paint()
        ..color = const Color(0xFFFF5722).withOpacity(0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), const Radius.circular(6)),
        glowPaint,
      );
    }

    // 2. Main Sign Board
    final boardPaint = Paint()..color = boardColor;
    final boardRect = Rect.fromLTWH(0, 0, w, h);
    canvas.drawRRect(
      RRect.fromRectAndRadius(boardRect, const Radius.circular(6)),
      boardPaint,
    );

    // 3. Thick Border
    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawRRect(
      RRect.fromRectAndRadius(boardRect.deflate(2.0), const Radius.circular(5)),
      borderPaint,
    );

    // 4. Thin inner divider line
    final innerPaint = Paint()
      ..color = innerColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(boardRect.deflate(5.0), const Radius.circular(4)),
      innerPaint,
    );

    // 5. Header Text
    final headerPainter = TextPainter(
      text: TextSpan(
        text: headerText,
        style: TextStyle(
          color: headerColor,
          fontWeight: FontWeight.bold,
          fontSize: cityName == 'mars' ? 6.8 : 7.5,
          letterSpacing: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    headerPainter.layout();
    headerPainter.paint(canvas, Offset(w * 0.5 - headerPainter.width * 0.5, 8));

    // 6. Main Text
    final mainPainter = TextPainter(
      text: TextSpan(
        text: 'WELCOME TO $stateName',
        style: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontWeight: FontWeight.w900,
          fontSize: 10,
          letterSpacing: 0.8,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    mainPainter.layout();
    mainPainter.paint(canvas, Offset(w * 0.5 - mainPainter.width * 0.5, 23));

    // 7. Footer Text
    final footerPainter = TextPainter(
      text: TextSpan(
        text: footerText,
        style: TextStyle(
          color: footerColor,
          fontWeight: FontWeight.w500,
          fontSize: 7.5,
          letterSpacing: 1.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    footerPainter.layout();
    footerPainter.paint(canvas, Offset(w * 0.5 - footerPainter.width * 0.5, 44));
  }
}
