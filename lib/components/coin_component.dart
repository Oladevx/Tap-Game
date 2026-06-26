import 'dart:math' as math;
import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../game/tap_escape_game.dart';
import 'player_component.dart';

class CoinComponent extends PositionComponent
    with HasGameReference<TapEscapeGame>, CollisionCallbacks {
  bool isPendingRemoval = false;
  double hoverTime = 0.0;
  double rotationAngle = 0.0;
  double baseY = 0.0;
  double xOffset = 0.0;

  CoinComponent({required double spawnY, this.xOffset = 0.0}) : super(size: Vector2(18, 18)) {
    baseY = spawnY;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Hitbox for collection
    await add(CircleHitbox());
  }

  @override
  void onMount() {
    super.onMount();
    position = Vector2(game.size.x + xOffset, baseY);
    // Randomize initial rotation phase so multiple coins on screen spin out of sync
    rotationAngle = math.Random().nextDouble() * math.pi;
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Scroll with map speed
    position.x -= game.currentSpeed * dt;

    // Gentle hover bobbing
    hoverTime += dt * 6.0;
    position.y = baseY + (math.sin(hoverTime) * 3.0);

    // Dynamic 3D rotation angle
    rotationAngle += dt * 4.0;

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
      
      // Award coin
      game.stateNotifier.collectCoin();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final double w = size.x;
    final double h = size.y;
    final double cx = w / 2;
    final double cy = h / 2;

    // Save and center for rotation
    canvas.save();
    canvas.translate(cx, cy);
    
    // Scale horizontal dynamically to create 3D spinning effect
    final scaleX = math.cos(rotationAngle);
    canvas.scale(scaleX, 1.0);

    // Gold outline
    final outerPaint = Paint()
      ..color = const Color(0xFFFFD700)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset.zero, w / 2, outerPaint);

    // Darker gold border
    final borderPaint = Paint()
      ..color = const Color(0xFFDAA520)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(Offset.zero, w / 2 - 1.0, borderPaint);

    // Inner gold shine circle
    final innerPaint = Paint()
      ..color = const Color(0xFFFFF8DC)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset.zero, w / 3, innerPaint);

    // Inner details - a tiny Naira symbol
    final detailPaint = Paint()
      ..color = const Color(0xFFDAA520)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    // Draw crossbars and diagonals for N Naira symbol
    final path = Path()
      ..moveTo(-w * 0.15, -h * 0.2)
      ..lineTo(-w * 0.15, h * 0.2)
      ..moveTo(-w * 0.15, -h * 0.2)
      ..lineTo(w * 0.15, h * 0.2)
      ..lineTo(w * 0.15, -h * 0.2)
      // Horizontal crossbars
      ..moveTo(-w * 0.2, -h * 0.05)
      ..lineTo(w * 0.2, -h * 0.05)
      ..moveTo(-w * 0.2, h * 0.05)
      ..lineTo(w * 0.2, h * 0.05);
    canvas.drawPath(path, detailPaint);

    canvas.restore();
  }
}
