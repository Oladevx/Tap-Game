import 'dart:math' as math;
import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../game/tap_escape_game.dart';
import 'player_component.dart';
import '../services/audio_synth.dart';

class AgberoComponent extends PositionComponent
    with HasGameReference<TapEscapeGame>, CollisionCallbacks {
  bool isPendingRemoval = false;
  bool isClinging = false;
  bool isFallingOff = false;
  double clingingTimer = 0.0;
  Vector2 clingingOffset = Vector2.zero();
  double waveTime = 0.0;
  double baseY = 0.0;
  late final ShapeHitbox hitbox;

  AgberoComponent() : super(size: Vector2(35, 55));

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    hitbox = RectangleHitbox(
      position: Vector2(4, 4),
      size: Vector2(size.x - 8, size.y - 8),
    );
    await add(hitbox);
  }

  @override
  void onMount() {
    super.onMount();
    baseY = game.size.y - size.y - 20.0; // Grounded
    position = Vector2(game.size.x, baseY);
  }

  @override
  void update(double dt) {
    super.update(dt);
    waveTime += dt;

    if (isClinging) {
      clingingTimer -= dt;
      // Position relative to the player
      position = game.player.position + clingingOffset;

      if (clingingTimer <= 0.0) {
        isClinging = false;
        isFallingOff = true;
      }
    } else if (isFallingOff) {
      // Fall off downwards and move backwards
      position.y += 250.0 * dt;
      position.x -= (game.currentSpeed + 100.0) * dt;

      if (position.y > game.size.y || position.x + size.x < 0) {
        if (!isPendingRemoval) {
          isPendingRemoval = true;
          game.removeLater(this);
        }
      }
    } else {
      // Normal scrolling
      position.x -= game.currentSpeed * dt;

      if (position.x + size.x < 0 && !isPendingRemoval) {
        isPendingRemoval = true;
        game.removeLater(this);
      }
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (other is PlayerComponent && !isClinging && !isFallingOff && !isPendingRemoval) {
      // 1. Invulnerability check (Turbo or Escort active)
      if (game.player.isTurbo || game.stateNotifier.isEscortActive) {
        isPendingRemoval = true;
        game.removeLater(this);
        AudioSynth.playLand(); // Crash/strike noise
        return;
      }

      // 2. Shield check
      if (game.stateNotifier.shieldLevel > 0) {
        game.stateNotifier.consumeShield();
        isPendingRemoval = true;
        game.removeLater(this);
        AudioSynth.playLand();
        return;
      }

      // 3. Normal Collision - Agbero clings and steals money!
      isClinging = true;
      clingingTimer = 1.5;
      
      // Position him hanging onto the rear or side bumper
      clingingOffset = Vector2(-size.x * 0.5, -size.y * 0.1);

      // Disable hitbox to avoid double triggering or blocking other obstacles
      hitbox.removeFromParent();

      // Steal coins
      game.stateNotifier.loseCoins(10);

      // Play voice cue
      AudioSynth.speak("Oya drop money!");
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final double w = size.x;
    final double h = size.y;

    // Save canvas for animations
    canvas.save();

    // Body paints
    final skinPaint = Paint()..color = const Color(0xFF5D4037); // Dark brown skin
    final shirtPaint = Paint()..color = const Color(0xFFD32F2F); // Red tank top
    final pantsPaint = Paint()..color = const Color(0xFF303F9F); // Blue jeans
    final shoePaint = Paint()..color = const Color(0xFF212121);
    final stickPaint = Paint()..color = const Color(0xFF795548)..strokeWidth = 3.0;

    // Legs
    canvas.drawRect(Rect.fromLTWH(w * 0.2, h * 0.7, w * 0.25, h * 0.25), pantsPaint);
    canvas.drawRect(Rect.fromLTWH(w * 0.55, h * 0.7, w * 0.25, h * 0.25), pantsPaint);
    canvas.drawRect(Rect.fromLTWH(w * 0.15, h * 0.95, w * 0.3, h * 0.05), shoePaint);
    canvas.drawRect(Rect.fromLTWH(w * 0.55, h * 0.95, w * 0.3, h * 0.05), shoePaint);

    // Torso (Shirt)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.15, h * 0.3, w * 0.7, h * 0.45),
        const Radius.circular(4),
      ),
      shirtPaint,
    );

    // Head
    canvas.drawCircle(Offset(w * 0.5, h * 0.18), w * 0.22, skinPaint);
    
    // Angry eyes
    final eyePaint = Paint()..color = const Color(0xFFFFFFFF);
    final pupilPaint = Paint()..color = const Color(0xFF000000);
    canvas.drawCircle(Offset(w * 0.42, h * 0.16), 2, eyePaint);
    canvas.drawCircle(Offset(w * 0.42, h * 0.16), 1, pupilPaint);
    canvas.drawCircle(Offset(w * 0.58, h * 0.16), 2, eyePaint);
    canvas.drawCircle(Offset(w * 0.58, h * 0.16), 1, pupilPaint);

    // Angry brow
    final browPaint = Paint()..color = const Color(0xFF000000)..strokeWidth = 1.5;
    canvas.drawLine(Offset(w * 0.35, h * 0.12), Offset(w * 0.65, h * 0.15), browPaint);

    // Left arm (resting or hanging on vehicle)
    canvas.drawRect(Rect.fromLTWH(w * -0.05, h * 0.3, w * 0.15, h * 0.25), skinPaint);

    // Right arm (waving stick)
    canvas.save();
    canvas.translate(w * 0.95, h * 0.35);
    final stickRotation = math.sin(waveTime * 10.0) * 0.5;
    canvas.rotate(stickRotation);
    
    // Draw arm going up
    canvas.drawLine(Offset.zero, const Offset(0, -15), Paint()..color = const Color(0xFF5D4037)..strokeWidth = 5.0);
    // Draw the stick in hand
    canvas.drawLine(const Offset(-4, -15), const Offset(12, -35), stickPaint);
    canvas.restore();

    canvas.restore();
  }
}
