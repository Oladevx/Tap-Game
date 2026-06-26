import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/parallax.dart';
import 'package:flutter/material.dart';
import '../game/tap_escape_game.dart';

class ParallaxBackground extends ParallaxComponent {
  ParallaxBackground() : super(priority: -1);

  TapEscapeGame get tapEscapeGame => game as TapEscapeGame;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    parallax = Parallax([]);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size = size;
  }

  @override
  void render(Canvas canvas) {
    if (size.x <= 0 || size.y <= 0) return;

    final String city = tapEscapeGame.stateNotifier.getActiveCityForScore(tapEscapeGame.stateNotifier.score);

    // Render Sky Gradient Background (replaces standard Canvas background color)
    _renderSkyGradient(canvas, city);

    // Calculate Y-parallax camera offset shift based on the player's Y position
    final double playerCenterY = tapEscapeGame.player.position.y + tapEscapeGame.player.size.y * 0.5;
    final double deviationY = (playerCenterY - size.y * 0.5);
    final double cameraYOffset = deviationY * 0.15;

    // Distant background dark skyline (slowest scroll, shift by cameraYOffset * 0.3)
    canvas.save();
    canvas.translate(0, -cameraYOffset * 0.3);
    _renderSkylineLayer(canvas, city);
    canvas.restore();

    // Mid-distance buildings (medium scroll, shift by cameraYOffset * 0.6)
    canvas.save();
    canvas.translate(0, -cameraYOffset * 0.6);
    _renderMidBuildingsLayer(canvas, city);
    canvas.restore();

    // Road markings near the bottom (fixed vertically to keep perfect alignment with player & obstacles)
    canvas.save();
    _renderRoadMarkingsLayer(canvas);
    canvas.restore();

    // Weather overlays based on city
    if (city == 'benin') {
      _renderRainOverlay(canvas);
    } else if (city == 'lokoja') {
      _renderFogOverlay(canvas);
    } else if (city == 'sokoto') {
      _renderSandstormOverlay(canvas);
    }
  }

  void _renderSkyGradient(Canvas canvas, String city) {
    List<Color> colors;
    if (city == 'ibadan') {
      colors = [const Color(0xFF02020A), const Color(0xFF0C0C1C)];
    } else if (city == 'benin') {
      colors = [const Color(0xFF14141A), const Color(0xFF252530)];
    } else if (city == 'enugu') {
      colors = [const Color(0xFF281C3F), const Color(0xFFD09075)];
    } else if (city == 'calabar') {
      colors = [const Color(0xFF00B0FF), const Color(0xFFE0F7FA)];
    } else if (city == 'ph') {
      colors = [const Color(0xFF0D324D), const Color(0xFF7F5A83)];
    } else if (city == 'lokoja') {
      colors = [const Color(0xFFFF5722), const Color(0xFFFFCC80)];
    } else if (city == 'abuja') {
      colors = [const Color(0xFF4A90E2), const Color(0xFF50E3C2)];
    } else if (city == 'kaduna') {
      colors = [const Color(0xFF3E2723), const Color(0xFFD84315)];
    } else if (city == 'kano') {
      colors = [const Color(0xFF422806), const Color(0xFF96632B)];
    } else if (city == 'zaria') {
      colors = [const Color(0xFF5D2E1F), const Color(0xFFB95A3B)];
    } else if (city == 'katsina') {
      colors = [const Color(0xFF8D4F00), const Color(0xFFFFA726)];
    } else if (city == 'sokoto') {
      colors = [const Color(0xFF0C0418), const Color(0xFF1A0A2D)];
    } else if (city == 'cotonou') {
      colors = [const Color(0xFFE65100), const Color(0xFF880E4F)];
    } else if (city == 'lome') {
      colors = [const Color(0xFF283593), const Color(0xFF00E5FF)];
    } else if (city == 'accra') {
      colors = [const Color(0xFF880E4F), const Color(0xFFFF7043)];
    } else if (city == 'abidjan') {
      colors = [const Color(0xFFBF360C), const Color(0xFF2E7D32)];
    } else {
      colors = [const Color(0xFF0D0D0D), const Color(0xFF28150A)];
    }

    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), bgPaint);

    if (city == 'ibadan' || city == 'sokoto') {
      // Draw Stars
      final starsPaint = Paint()..color = Colors.white.withOpacity(0.4);
      final random = math.Random(city == 'sokoto' ? 888 : 42);
      final numStars = city == 'sokoto' ? 45 : 30;
      for (int i = 0; i < numStars; i++) {
        final sx = random.nextDouble() * size.x;
        final sy = random.nextDouble() * size.y * 0.45;
        canvas.drawCircle(Offset(sx, sy), 1.2, starsPaint);
      }
      // Moon
      final moonGlow = Paint()
        ..color = const Color(0xFFFFD700).withOpacity(0.06)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
      canvas.drawCircle(Offset(size.x * 0.85, size.y * 0.2), 35, moonGlow);
      final moonSolid = Paint()..color = const Color(0xFFFFD700).withOpacity(0.8);
      canvas.drawCircle(Offset(size.x * 0.85, size.y * 0.2), 18, moonSolid);
    }



    if (city == 'abuja') {
      // Sun
      final sunGlow = Paint()
        ..color = const Color(0xFFFFE082).withOpacity(0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
      canvas.drawCircle(Offset(size.x * 0.2, size.y * 0.25), 45, sunGlow);
      final sunSolid = Paint()..color = const Color(0xFFFFF59D);
      canvas.drawCircle(Offset(size.x * 0.2, size.y * 0.25), 20, sunSolid);
    }
  }

  void _renderRainOverlay(Canvas canvas) {
    final rainPaint = Paint()
      ..color = const Color(0xFFA5C5E8).withOpacity(0.3)
      ..strokeWidth = 1.2;
    final random = math.Random(999);
    for (int i = 0; i < 35; i++) {
      final rx = random.nextDouble() * size.x;
      final ry = random.nextDouble() * size.y;
      canvas.drawLine(
        Offset(rx, ry),
        Offset(rx - 6, ry + 18),
        rainPaint,
      );
    }
  }

  void _renderFogOverlay(Canvas canvas) {
    final fogPaint = Paint()
      ..color = Colors.white.withOpacity(0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y * 0.8), fogPaint);

    final wispPaint = Paint()
      ..color = Colors.white.withOpacity(0.12)
      ..style = PaintingStyle.fill;
    canvas.drawOval(Rect.fromLTWH(-50, size.y * 0.35, size.x + 100, size.y * 0.12), wispPaint);
    canvas.drawOval(Rect.fromLTWH(-50, size.y * 0.55, size.x + 100, size.y * 0.15), wispPaint);
  }

  void _renderSandstormOverlay(Canvas canvas) {
    final sandPaint = Paint()
      ..color = const Color(0xFFD2B48C).withOpacity(0.22)
      ..strokeWidth = 2.0;

    final random = math.Random(555);
    for (int i = 0; i < 25; i++) {
      final sx = random.nextDouble() * size.x;
      final sy = random.nextDouble() * size.y;
      final len = 20.0 + random.nextDouble() * 30.0;
      canvas.drawLine(
        Offset(sx, sy),
        Offset(sx + len, sy + random.nextDouble() * 4.0 - 2.0),
        sandPaint,
      );
    }

    final stormPaint = Paint()
      ..color = const Color(0xFFD7A15C).withOpacity(0.15);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), stormPaint);
  }

  void _renderSkylineLayer(Canvas canvas, String city) {
    if (city == 'cotonou') {
      final palmPaint = Paint()..color = const Color(0xFF210F04);
      final double scroll = (tapEscapeGame.gameTime * tapEscapeGame.currentSpeed * 0.15) % 300.0;
      double px = -scroll;
      while (px < size.x + 100) {
        final path = Path()
          ..moveTo(px + 40, size.y)
          ..quadraticBezierTo(px + 35, size.y - 40, px + 30, size.y - 80)
          ..lineTo(px + 33, size.y - 80)
          ..quadraticBezierTo(px + 38, size.y - 40, px + 43, size.y)
          ..close();
        canvas.drawPath(path, palmPaint);
        canvas.drawOval(Rect.fromCenter(center: Offset(px + 30, size.y - 80), width: 35, height: 8), palmPaint);
        canvas.drawOval(Rect.fromCenter(center: Offset(px + 30, size.y - 80), width: 8, height: 35), palmPaint);
        px += 300;
      }
      return;
    }

    if (city == 'lome') {
      final palmPaint = Paint()..color = const Color(0xFF111E25);
      final double scroll = (tapEscapeGame.gameTime * tapEscapeGame.currentSpeed * 0.15) % 250.0;
      double px = -scroll;
      while (px < size.x + 100) {
        final path = Path()
          ..moveTo(px + 40, size.y)
          ..quadraticBezierTo(px + 35, size.y - 45, px + 30, size.y - 90)
          ..lineTo(px + 33, size.y - 90)
          ..quadraticBezierTo(px + 38, size.y - 45, px + 43, size.y)
          ..close();
        canvas.drawPath(path, palmPaint);
        canvas.drawOval(Rect.fromCenter(center: Offset(px + 30, size.y - 90), width: 45, height: 9), palmPaint);
        canvas.drawOval(Rect.fromCenter(center: Offset(px + 30, size.y - 90), width: 9, height: 45), palmPaint);
        px += 250;
      }
      return;
    }

    if (city == 'accra') {
      final accraPaint = Paint()..color = const Color(0xFF1E101A);
      final double scroll = (tapEscapeGame.gameTime * tapEscapeGame.currentSpeed * 0.12) % 350.0;
      double ax = -scroll;
      while (ax < size.x + 120) {
        canvas.drawRect(Rect.fromLTWH(ax + 30, size.y - 120, 20, 120), accraPaint);
        canvas.drawCircle(Offset(ax + 40, size.y - 120), 12, accraPaint);
        canvas.drawRect(Rect.fromLTWH(ax + 25, size.y - 130, 30, 10), accraPaint);
        final lightPaint = Paint()..color = const Color(0xFFFFD54F).withOpacity(0.35)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
        canvas.drawCircle(Offset(ax + 40, size.y - 125), 18, lightPaint);
        ax += 350;
      }
      return;
    }

    if (city == 'abidjan') {
      final skyscraperPaint = Paint()..color = const Color(0xFF112211);
      final double scroll = (tapEscapeGame.gameTime * tapEscapeGame.currentSpeed * 0.13) % 400.0;
      double ax = -scroll;
      while (ax < size.x + 150) {
        canvas.drawRect(Rect.fromLTWH(ax + 20, size.y - 140, 45, 140), skyscraperPaint);
        canvas.drawRect(Rect.fromLTWH(ax + 75, size.y - 180, 35, 180), skyscraperPaint);
        final spire = Path()
          ..moveTo(ax + 75, size.y - 180)
          ..lineTo(ax + 92, size.y - 210)
          ..lineTo(ax + 110, size.y - 180)
          ..close();
        canvas.drawPath(spire, skyscraperPaint);
        canvas.drawRect(Rect.fromLTWH(ax + 120, size.y - 110, 40, 110), skyscraperPaint);
        ax += 400;
      }
      return;
    }



    if (city == 'abuja') {
      // Draw Zuma Rock Silhouette
      final zumaPaint = Paint()..color = const Color(0xFF0F1E26);
      final zumaPath = Path()
        ..moveTo(size.x * 0.45, size.y)
        ..quadraticBezierTo(size.x * 0.65, size.y - 140, size.x * 0.85, size.y)
        ..close();
      canvas.drawPath(zumaPath, zumaPaint);
      return;
    }

    if (city == 'enugu') {
      // Rolling green hills (Udi Hills)
      final hillsPaint = Paint()..color = const Color(0xFF132A11);
      final hillsPath = Path()
        ..moveTo(0, size.y)
        ..quadraticBezierTo(size.x * 0.25, size.y - 80, size.x * 0.5, size.y - 30)
        ..quadraticBezierTo(size.x * 0.75, size.y - 100, size.x, size.y)
        ..lineTo(size.x, size.y)
        ..close();
      canvas.drawPath(hillsPath, hillsPaint);
      return;
    }

    if (city == 'calabar') {
      final hillsPaint = Paint()..color = const Color(0xFF0D5E58).withOpacity(0.35);
      final hillsPath = Path()
        ..moveTo(0, size.y)
        ..quadraticBezierTo(size.x * 0.3, size.y - 50, size.x * 0.6, size.y - 20)
        ..quadraticBezierTo(size.x * 0.8, size.y - 60, size.x, size.y)
        ..close();
      canvas.drawPath(hillsPath, hillsPaint);
      return;
    }

    if (city == 'lokoja') {
      final pattiPaint = Paint()..color = const Color(0xFF5D4037).withOpacity(0.45);
      final pattiPath = Path()
        ..moveTo(size.x * 0.1, size.y)
        ..lineTo(size.x * 0.25, size.y - 90)
        ..lineTo(size.x * 0.55, size.y - 90)
        ..lineTo(size.x * 0.7, size.y)
        ..close();
      canvas.drawPath(pattiPath, pattiPaint);
      
      final waterPaint = Paint()..color = const Color(0xFF0D47A1).withOpacity(0.25);
      canvas.drawRect(Rect.fromLTWH(0, size.y - 12, size.x, 12), waterPaint);
      return;
    }

    if (city == 'kaduna') {
      final archPaint = Paint()..color = const Color(0xFF4E342E).withOpacity(0.5);
      final archPath = Path()
        ..moveTo(size.x * 0.2, size.y)
        ..lineTo(size.x * 0.2, size.y - 80)
        ..lineTo(size.x * 0.3, size.y - 100)
        ..lineTo(size.x * 0.4, size.y - 80)
        ..lineTo(size.x * 0.4, size.y)
        ..close();
      canvas.drawPath(archPath, archPaint);
      return;
    }

    if (city == 'kano') {
      // Draw Kano Ancient Gates
      final clayPaint = Paint()..color = const Color(0xFF2C1605);
      final gatePath = Path()
        ..moveTo(size.x * 0.6, size.y)
        ..lineTo(size.x * 0.6, size.y - 70)
        ..lineTo(size.x * 0.64, size.y - 85)
        ..lineTo(size.x * 0.74, size.y - 85)
        ..lineTo(size.x * 0.78, size.y - 70)
        ..lineTo(size.x * 0.78, size.y)
        ..close();
      canvas.drawPath(gatePath, clayPaint);
      return;
    }

    if (city == 'zaria') {
      // Draw Zaria traditional clay walls & turrets silhouette
      final clayPaint = Paint()..color = const Color(0xFF3E1A0F).withOpacity(0.35);
      final zariaPath = Path()
        ..moveTo(size.x * 0.1, size.y)
        ..lineTo(size.x * 0.1, size.y - 70)
        ..quadraticBezierTo(size.x * 0.2, size.y - 100, size.x * 0.3, size.y - 70)
        ..lineTo(size.x * 0.3, size.y)
        ..moveTo(size.x * 0.45, size.y)
        ..lineTo(size.x * 0.45, size.y - 90)
        ..quadraticBezierTo(size.x * 0.55, size.y - 120, size.x * 0.65, size.y - 90)
        ..lineTo(size.x * 0.65, size.y)
        ..close();
      canvas.drawPath(zariaPath, clayPaint);
      return;
    }

    if (city == 'katsina') {
      // Draw Gobarau Minaret outline
      final minaretPaint = Paint()..color = const Color(0xFF5D2A00).withOpacity(0.35);
      final minaretPath = Path()
        ..moveTo(size.x * 0.3, size.y)
        ..lineTo(size.x * 0.3, size.y - 120)
        ..lineTo(size.x * 0.34, size.y - 135)
        ..lineTo(size.x * 0.38, size.y - 120)
        ..lineTo(size.x * 0.38, size.y)
        ..close();
      canvas.drawPath(minaretPath, minaretPaint);
      return;
    }

    if (city == 'sokoto') {
      // Sokoto desert dunes silhouette
      final dunesPaint = Paint()..color = const Color(0xFF281F5D).withOpacity(0.4);
      final dunesPath = Path()
        ..moveTo(0, size.y)
        ..quadraticBezierTo(size.x * 0.3, size.y - 65, size.x * 0.6, size.y - 30)
        ..quadraticBezierTo(size.x * 0.85, size.y - 75, size.x, size.y)
        ..close();
      canvas.drawPath(dunesPath, dunesPaint);
      return;
    }

    // Default: Skyline Buildings (Lagos, Ibadan, Benin, PH)
    final paint = Paint()
      ..color = city == 'ibadan' 
          ? const Color(0xFF04040E)
          : const Color(0xFF130A04).withOpacity(0.35);

    final double scrollOffset = (tapEscapeGame.gameTime * tapEscapeGame.currentSpeed * 0.15) % 425.0;
    final buildingHeights = [150.0, 220.0, 170.0, 260.0, 190.0, 240.0, 160.0];
    final double buildingWidth = 70.0;
    final double buildingGap = 15.0;
    final double stepWidth = buildingWidth + buildingGap;

    final double startY = size.y;
    double currentX = -scrollOffset;

    while (currentX < size.x + stepWidth) {
      for (int i = 0; i < buildingHeights.length; i++) {
        final h = buildingHeights[i];
        
        if (city == 'ibadan') {
          // Draw rusty brown peaked roofs
          final roofPath = Path()
            ..moveTo(currentX, startY)
            ..lineTo(currentX + buildingWidth * 0.5, startY - h * 0.5)
            ..lineTo(currentX + buildingWidth, startY)
            ..close();
          canvas.drawPath(roofPath, paint);
        } else if (city == 'benin') {
          // Draw clay mounds/ramparts
          final moundPath = Path()
            ..moveTo(currentX, startY)
            ..quadraticBezierTo(currentX + buildingWidth * 0.5, startY - h * 0.3, currentX + buildingWidth, startY)
            ..close();
          canvas.drawPath(moundPath, paint);
        } else {
          // Normal skyscrapers
          canvas.drawRect(
            Rect.fromLTWH(currentX, startY - h, buildingWidth, h),
            paint,
          );
        }

        // Draw windows on non-custom buildings
        if (city != 'ibadan' && city != 'benin') {
          final windowPaint = Paint()..color = const Color(0xFFFFD54F).withOpacity(0.12);
          for (double wy = startY - h + 20; wy < startY - 30; wy += 25) {
            if ((currentX + wy).toInt() % 3 != 0) {
              canvas.drawRect(
                Rect.fromLTWH(currentX + 10, wy, 8, 6),
                windowPaint,
              );
              canvas.drawRect(
                Rect.fromLTWH(currentX + 30, wy, 8, 6),
                windowPaint,
              );
            }
          }
        }
        currentX += stepWidth;
      }
    }
  }

  void _renderMidBuildingsLayer(Canvas canvas, String city) {


    if (city == 'kano' || city == 'zaria' || city == 'katsina' || city == 'sokoto') {
      Color duneColor;
      double peakY1;
      double peakY2;
      
      if (city == 'kano') {
        duneColor = const Color(0xFF63441B);
        peakY1 = 45;
        peakY2 = 50;
      } else if (city == 'zaria') {
        duneColor = const Color(0xFF4C2216);
        peakY1 = 40;
        peakY2 = 45;
      } else if (city == 'katsina') {
        duneColor = const Color(0xFF703D00);
        peakY1 = 50;
        peakY2 = 55;
      } else {
        duneColor = const Color(0xFF2E1C7A);
        peakY1 = 60;
        peakY2 = 65;
      }

      final dunePaint = Paint()..color = duneColor;
      final dunePath = Path()
        ..moveTo(0, size.y)
        ..quadraticBezierTo(size.x * 0.3, size.y - peakY1, size.x * 0.6, size.y - 15)
        ..quadraticBezierTo(size.x * 0.8, size.y - peakY2, size.x, size.y)
        ..lineTo(size.x, size.y)
        ..close();
      canvas.drawPath(dunePath, dunePaint);
      return;
    }

    final paint = Paint()
      ..color = city == 'ibadan'
          ? const Color(0xFF080816)
          : const Color(0xFF221105).withOpacity(0.55);
    final paintDarker = Paint()
      ..color = city == 'ibadan'
          ? const Color(0xFF05050F)
          : const Color(0xFF180D03).withOpacity(0.6);

    final double scrollOffset = (tapEscapeGame.gameTime * tapEscapeGame.currentSpeed * 0.45) % 550.0;
    final buildingHeights = [90.0, 150.0, 110.0, 170.0, 100.0, 135.0, 120.0];
    final double buildingWidth = 90.0;
    final double buildingGap = 20.0;
    final double stepWidth = buildingWidth + buildingGap;

    final double startY = size.y;
    double currentX = -scrollOffset;

    final windowYellowPaint = Paint()..color = const Color(0xFFFFE082).withOpacity(city == 'ibadan' ? 0.35 : 0.2);
    final windowBluePaint = Paint()..color = const Color(0xFF64B5F6).withOpacity(city == 'ibadan' ? 0.25 : 0.15);
    final acUnitPaint = Paint()..color = const Color(0xFF333333).withOpacity(0.5);

    while (currentX < size.x + stepWidth) {
      for (int i = 0; i < buildingHeights.length; i++) {
        final h = buildingHeights[i];
        
        // Midground building body
        canvas.drawRect(
          Rect.fromLTWH(currentX, startY - h, buildingWidth, h),
          i % 2 == 0 ? paint : paintDarker,
        );

        // Windows with warm yellow / cool blue lights
        for (double wy = startY - h + 12; wy < startY - 40; wy += 18) {
          final isLit = (currentX.toInt() + wy.toInt()) % 4 != 0;
          if (isLit) {
            final winPaint = (currentX.toInt() + wy.toInt()) % 5 == 0 ? windowBluePaint : windowYellowPaint;
            canvas.drawRect(Rect.fromLTWH(currentX + 8, wy, 12, 8), winPaint);
            canvas.drawRect(Rect.fromLTWH(currentX + 35, wy, 12, 8), winPaint);
            canvas.drawRect(Rect.fromLTWH(currentX + 62, wy, 12, 8), winPaint);
          }
        }

        if (i % 3 == 1 && city != 'ibadan') {
          canvas.drawRect(Rect.fromLTWH(currentX + buildingWidth - 6, startY - h + 35, 8, 6), acUnitPaint);
          canvas.drawRect(Rect.fromLTWH(currentX + buildingWidth - 6, startY - h + 70, 8, 6), acUnitPaint);
        }

        currentX += stepWidth;
      }
    }

    // === Roadside Kiosks / Stalls ===
    final kioskPaint = Paint()..color = const Color(0xFF2D1B0E).withOpacity(0.7);
    final kioskRoofPaint = Paint()..color = const Color(0xFF3E7C17).withOpacity(0.5);
    final double kioskScroll = (tapEscapeGame.gameTime * tapEscapeGame.currentSpeed * 0.7) % 350.0;
    double kioskX = -kioskScroll;
    while (kioskX < size.x + 100) {
      canvas.drawRect(Rect.fromLTWH(kioskX, startY - 168, 35, 22), kioskPaint);
      canvas.drawRect(Rect.fromLTWH(kioskX - 3, startY - 172, 41, 5), kioskRoofPaint);
      kioskX += 350.0;
    }

    // === Utility Poles ===
    final polePaint = Paint()..color = const Color(0xFF3E2723).withOpacity(0.6)..strokeWidth = 3.0;
    final wirePaint = Paint()..color = const Color(0xFF1A1A1A).withOpacity(0.35)..strokeWidth = 1.0..style = PaintingStyle.stroke;

    final double poleInterval = 280.0;
    final double poleScroll = (tapEscapeGame.gameTime * tapEscapeGame.currentSpeed * 0.65) % poleInterval;
    double poleX = -poleScroll;
    while (poleX < size.x + poleInterval) {
      canvas.drawLine(Offset(poleX, startY - 250), Offset(poleX, startY - 145), polePaint);
      canvas.drawLine(Offset(poleX - 18, startY - 245), Offset(poleX + 18, startY - 245), Paint()..color = const Color(0xFF3E2723).withOpacity(0.6)..strokeWidth = 2.0);

      final nextPoleX = poleX + poleInterval;
      final wirePath = Path()
        ..moveTo(poleX + 18, startY - 245)
        ..quadraticBezierTo((poleX + nextPoleX) / 2, startY - 210, nextPoleX - 18, startY - 245);
      canvas.drawPath(wirePath, wirePaint);

      final wire2Path = Path()
        ..moveTo(poleX + 15, startY - 240)
        ..quadraticBezierTo((poleX + nextPoleX) / 2, startY - 200, nextPoleX - 15, startY - 240);
      canvas.drawPath(wire2Path, wirePaint);

      poleX += poleInterval;
    }
  }

  void _renderRoadMarkingsLayer(Canvas canvas) {


    final double roadTopY = size.y - 120.0;
    final double sidewalkTopY = size.y - 145.0;
    final double curbTopY = size.y - 127.0;

    // 1. Concrete Walkway Top Surface
    final walkwayPaint = Paint()..color = const Color(0xFF424242);
    canvas.drawRect(
      Rect.fromLTWH(0, sidewalkTopY, size.x, curbTopY - sidewalkTopY),
      walkwayPaint,
    );

    // Concrete walkway slab joints (vertical spacing)
    final slabJointPaint = Paint()
      ..color = const Color(0xFF2C2C2C)
      ..strokeWidth = 1.5;
    final double slabInterval = 120.0;
    final double slabScrollOffset = (tapEscapeGame.gameTime * tapEscapeGame.currentSpeed) % slabInterval;
    double currentSlabX = -slabScrollOffset;
    while (currentSlabX < size.x) {
      canvas.drawLine(
        Offset(currentSlabX, sidewalkTopY),
        Offset(currentSlabX, curbTopY),
        slabJointPaint,
      );
      currentSlabX += slabInterval;
    }

    // 2. Yellow & Black striped curb stones (Lagos signature style!)
    final double curbBlockWidth = 60.0;
    final double curbScrollOffset = (tapEscapeGame.gameTime * tapEscapeGame.currentSpeed) % (curbBlockWidth * 2);
    double currentCurbX = -curbScrollOffset;
    
    final curbYellowPaint = Paint()..color = const Color(0xFFFFD54F);
    final curbBlackPaint = Paint()..color = const Color(0xFF212121);
    
    while (currentCurbX < size.x + curbBlockWidth) {
      canvas.drawRect(
        Rect.fromLTWH(currentCurbX, curbTopY, curbBlockWidth, roadTopY - curbTopY),
        curbYellowPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(currentCurbX + curbBlockWidth, curbTopY, curbBlockWidth, roadTopY - curbTopY),
        curbBlackPaint,
      );
      currentCurbX += curbBlockWidth * 2;
    }

    // 2b. Open gutter/drain channel between curb and road
    final gutterPaint = Paint()..color = const Color(0xFF0D0D0D);
    canvas.drawRect(
      Rect.fromLTWH(0, roadTopY, size.x, 4.0),
      gutterPaint,
    );
    // Gutter water shimmer
    final shimmerPaint = Paint()..color = const Color(0xFF1A3636).withOpacity(0.3);
    final double shimmerScroll = (tapEscapeGame.gameTime * tapEscapeGame.currentSpeed * 0.8) % 60.0;
    double shimmerX = -shimmerScroll;
    while (shimmerX < size.x) {
      canvas.drawRect(
        Rect.fromLTWH(shimmerX, roadTopY + 1, 15, 2),
        shimmerPaint,
      );
      shimmerX += 60.0;
    }

    // 3. Asphalt Road
    final asphaltPaint = Paint()..color = const Color(0xFF1E1E1E);
    canvas.drawRect(
      Rect.fromLTWH(0, roadTopY + 4, size.x, size.y - roadTopY - 4),
      asphaltPaint,
    );

    // Road surface texture — subtle asphalt grain
    final grainPaint = Paint()..color = const Color(0xFF252525);
    final double grainInterval = 35.0;
    final double grainScroll = (tapEscapeGame.gameTime * tapEscapeGame.currentSpeed) % grainInterval;
    double grainX = -grainScroll;
    while (grainX < size.x) {
      canvas.drawRect(
        Rect.fromLTWH(grainX, size.y - 90, 2, 1),
        grainPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(grainX + 12, size.y - 55, 1.5, 1),
        grainPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(grainX + 25, size.y - 35, 2, 1),
        grainPaint,
      );
      grainX += grainInterval;
    }

    // Dynamic scrolling oil stains on the road
    final oilPaint = Paint()..color = const Color(0xFF151515);
    final double oilInterval = 280.0;
    final double oilScrollOffset = (tapEscapeGame.gameTime * tapEscapeGame.currentSpeed) % oilInterval;
    double currentOilX = -oilScrollOffset;
    while (currentOilX < size.x) {
      canvas.drawOval(
        Rect.fromLTWH(currentOilX + 40, size.y - 95.0, 35, 8),
        oilPaint,
      );
      canvas.drawOval(
        Rect.fromLTWH(currentOilX + 160, size.y - 45.0, 20, 5),
        oilPaint,
      );
      currentOilX += oilInterval;
    }

    // Tire marks / skid marks on road
    final skidPaint = Paint()
      ..color = const Color(0xFF121212)
      ..strokeWidth = 2.5;
    final double skidInterval = 400.0;
    final double skidScroll = (tapEscapeGame.gameTime * tapEscapeGame.currentSpeed) % skidInterval;
    double skidX = -skidScroll;
    while (skidX < size.x) {
      canvas.drawLine(
        Offset(skidX, size.y - 70),
        Offset(skidX + 45, size.y - 68),
        skidPaint,
      );
      canvas.drawLine(
        Offset(skidX + 5, size.y - 65),
        Offset(skidX + 50, size.y - 63),
        skidPaint,
      );
      skidX += skidInterval;
    }

    // 4. Top Solid Edge Line
    final whiteLinePaint = Paint()..color = const Color(0xFFD6D6D6);
    canvas.drawRect(
      Rect.fromLTWH(0, size.y - 110.0, size.x, 2.0),
      whiteLinePaint,
    );

    // 5. Center Dashed Yellow Lane Divider
    final yellowPaint = Paint()..color = const Color(0xFFFFD54F);
    final double dashWidth = 50.0;
    final double dashGap = 40.0;
    final double dashInterval = dashWidth + dashGap;
    final double dashScrollOffset = (tapEscapeGame.gameTime * tapEscapeGame.currentSpeed) % dashInterval;

    double currentDashX = -dashScrollOffset;
    while (currentDashX < size.x) {
      canvas.drawRect(
        Rect.fromLTWH(currentDashX, size.y - 60.0, dashWidth, 3.0),
        yellowPaint,
      );
      currentDashX += dashInterval;
    }

    // 6. Bottom Solid Edge Line
    canvas.drawRect(
      Rect.fromLTWH(0, size.y - 10.0, size.x, 2.0),
      whiteLinePaint,
    );

    // 7. Roadside debris / trash near curb edge
    final debrisPaint = Paint()..color = const Color(0xFF4E342E).withOpacity(0.4);
    final double debrisInterval = 220.0;
    final double debrisScroll = (tapEscapeGame.gameTime * tapEscapeGame.currentSpeed) % debrisInterval;
    double debrisX = -debrisScroll;
    while (debrisX < size.x) {
      // Small irregular debris shapes
      canvas.drawRect(
        Rect.fromLTWH(debrisX + 10, size.y - 108, 5, 3),
        debrisPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(debrisX + 80, size.y - 106, 3, 4),
        debrisPaint,
      );
      canvas.drawOval(
        Rect.fromLTWH(debrisX + 150, size.y - 109, 6, 2),
        debrisPaint,
      );
      debrisX += debrisInterval;
    }
  }
}
