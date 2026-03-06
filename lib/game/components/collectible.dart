import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flutter/material.dart';

enum CollectibleType { gem, dreamPiece }

class Collectible extends PositionComponent with HasGameRef, CollisionCallbacks {
  final CollectibleType collectibleType;
  final VoidCallback onCollected;
  bool collected = false;
  double _floatTimer = 0;
  double _sparkleTimer = 0;
  double _collectTimer = 0;
  double _rotationTimer = 0;
  double _glowPulse = 0;

  SpriteComponent? gemSprite;

  Collectible({
    required Vector2 position,
    required this.collectibleType,
    required this.onCollected,
  }) : super(
          position: position,
          size: Vector2(28, 28),
          anchor: Anchor.center,
        );

  @override
  Future<void> onLoad() async {
    if (collectibleType == CollectibleType.gem) {
      try {
        final sprite = Sprite(Flame.images.fromCache('gem.png'));
        gemSprite = SpriteComponent(
          sprite: sprite,
          size: Vector2(36, 36),
          position: Vector2(14, 14),
          anchor: Anchor.center,
        );
        add(gemSprite!);
      } catch (e) {
        // Fallback - no sprite
      }
    }
    add(RectangleHitbox(isSolid: true));
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (!collected && other.runtimeType.toString() == 'Player') {
      collected = true;
      onCollected();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (collected) {
      _collectTimer += dt;
      if (_collectTimer > 0.4) {
        removeFromParent();
      }
      return;
    }
    
    _floatTimer += dt * 3;
    _sparkleTimer += dt;
    _rotationTimer += dt;
    _glowPulse += dt * 4;
  }

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;

    if (collected) {
      if (gemSprite != null) {
        gemSprite!.setOpacity(0.0);
      }
      canvas.save();
      final scale = 1.0 + (_collectTimer * 6);
      final opacity = (1.0 - (_collectTimer / 0.4)).clamp(0.0, 1.0);
      canvas.translate(w / 2, h / 2);
      canvas.scale(scale);
      canvas.translate(-w / 2, -h / 2);
      
      // Collection burst ring
      final ringPaint = Paint()
        ..color = (collectibleType == CollectibleType.gem 
          ? const Color(0xFF64FFDA) 
          : const Color(0xFFFFD700)).withOpacity(opacity * 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(Offset(w / 2, h / 2), w / 2, ringPaint);
      
      // Inner flash
      final p = Paint()..color = Colors.white.withOpacity(opacity);
      canvas.drawCircle(Offset(w / 2, h / 2), w * 0.3, p);
      canvas.restore();
      return;
    }
    
    // Float animation
    final floatY = sin(_floatTimer) * 4;

    if (gemSprite != null) {
      gemSprite!.position = Vector2(14, 14 + floatY);
    }

    // Glow ring behind gem
    if (collectibleType == CollectibleType.gem) {
      final glowSize = 0.5 + 0.15 * sin(_glowPulse).abs();
      final glowPaint = Paint()
        ..color = const Color(0xFF64FFDA).withOpacity(0.15 * (0.5 + 0.5 * sin(_glowPulse)));
      canvas.drawCircle(Offset(w / 2, h / 2 + floatY), w * glowSize, glowPaint);
    }

    // Sparkles around item
    _drawSparkles(canvas, w, h, floatY);

    if (collectibleType == CollectibleType.dreamPiece) {
      canvas.save();
      canvas.translate(0, floatY);
      final paint = Paint();
      _drawDreamPiece(canvas, paint, w, h);
      canvas.restore();
    }
  }

  void _drawSparkles(Canvas canvas, double w, double h, double floatY) {
    final sparkleColor = collectibleType == CollectibleType.gem
        ? const Color(0xFF64FFDA)
        : const Color(0xFFFFD700);
    
    final paint = Paint()..color = sparkleColor.withOpacity(0.6);
    for (int i = 0; i < 4; i++) {
      final angle = _sparkleTimer * 1.5 + i * pi / 2;
      final dist = w * 0.6 + sin(_sparkleTimer * 2 + i) * 3;
      final sx = w / 2 + cos(angle) * dist;
      final sy = h / 2 + floatY + sin(angle) * dist * 0.6;
      final sparkleSize = 1.0 + 0.5 * sin(_sparkleTimer * 3 + i).abs();
      canvas.drawCircle(Offset(sx, sy), sparkleSize, paint);
    }
  }

  void _drawDreamPiece(Canvas canvas, Paint paint, double w, double h) {
    final center = Offset(w / 2, h / 2);

    // Outer glow pulsing
    final glowR = w * 0.8 + sin(_glowPulse) * 3;
    paint.color = const Color(0xFFFFD700).withOpacity(0.2 + 0.1 * sin(_glowPulse));
    canvas.drawCircle(center, glowR, paint);

    // Rotating star
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(_rotationTimer * 0.5);
    canvas.translate(-center.dx, -center.dy);

    // Star shape
    final starPath = _createStarPath(center, w * 0.5, w * 0.22, 5);
    paint.color = const Color(0xFFFFD700);
    canvas.drawPath(starPath, paint);

    // Inner star highlight
    final innerStarPath = _createStarPath(center, w * 0.28, w * 0.12, 5);
    paint.color = const Color(0xFFFFF176);
    canvas.drawPath(innerStarPath, paint);

    canvas.restore();

    // Orbiting sparkles
    paint.color = Colors.white;
    for (int i = 0; i < 6; i++) {
      final angle = _sparkleTimer * 2 + i * pi / 3;
      final sx = center.dx + cos(angle) * w * 0.6;
      final sy = center.dy + sin(angle) * h * 0.6;
      canvas.drawCircle(Offset(sx, sy), 1.5, paint);
    }
  }

  Path _createStarPath(Offset center, double outerR, double innerR, int points) {
    final path = Path();
    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerR : innerR;
      final angle = (i * pi / points) - pi / 2;
      final x = center.dx + cos(angle) * r;
      final y = center.dy + sin(angle) * r;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }
}
