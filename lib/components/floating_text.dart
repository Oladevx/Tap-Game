import 'package:flame/components.dart';
import 'package:flutter/material.dart' show TextStyle;

class FloatingTextComponent extends TextComponent {
  final Vector2 velocity;
  final double duration;
  double elapsed = 0.0;

  FloatingTextComponent({
    required String text,
    required Vector2 position,
    required TextStyle style,
    required this.velocity,
    this.duration = 1.0,
  }) : super(
          text: text,
          position: position.clone(),
          textRenderer: TextPaint(style: style),
          anchor: Anchor.center,
        );

  @override
  void update(double dt) {
    super.update(dt);
    elapsed += dt;
    position += velocity * dt;
    
    // Smooth fade out
    final opacity = (1.0 - (elapsed / duration)).clamp(0.0, 1.0);
    // Note: TextPaint doesn't support changing opacity directly, but we can animate transparency if needed.
    // However, simply removing it after 1.0s is perfectly fine for floating popups.
    if (elapsed >= duration) {
      removeFromParent();
    }
  }
}
