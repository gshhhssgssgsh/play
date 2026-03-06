import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class Goal extends PositionComponent with HasGameRef, CollisionCallbacks {
  final VoidCallback onReached;
  double _animTimer = 0;
  bool _reached = false;
  double _celebrateTimer = 0;

  Goal({
    required Vector2 position,
    required this.onReached,
  }) : super(
          position: position,
          size: Vector2(50, 70),
          anchor: Anchor.bottomCenter,
        );

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox(isSolid: true));
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (!_reached && other.runtimeType.toString() == 'Player') {
      _reached = true;
      onReached();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _animTimer += dt;
    if (_reached) {
      _celebrateTimer += dt;
    }
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint();
    final w = size.x;
    final h = size.y;

    // Ground glow
    if (!_reached) {
      final glowRadius = w * 0.8 + sin(_animTimer * 2) * 5;
      paint.color = const Color(0xFFFFD700).withOpacity(0.08 + 0.04 * sin(_animTimer * 2));
      canvas.drawCircle(Offset(w / 2, h), glowRadius, paint);
    }

    // Door frame with depth
    paint.color = const Color(0xFF4E342E);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 2, w, h - 2),
        const Radius.circular(10),
      ),
      paint,
    );

    // Door inner frame
    paint.color = const Color(0xFF3E2723);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(3, 5, w - 6, h - 7),
        const Radius.circular(8),
      ),
      paint,
    );

    // Door body gradient
    final doorGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: _reached
          ? [const Color(0xFFFFFFFF), const Color(0xFFFFF176)]
          : [const Color(0xFFFFD700), const Color(0xFFFF8F00)],
    );
    paint.shader = doorGradient.createShader(
      Rect.fromLTWH(6, 8, w - 12, h - 12),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(6, 8, w - 12, h - 12),
        const Radius.circular(6),
      ),
      paint,
    );
    paint.shader = null;

    // Door arch
    paint.color = const Color(0xFF4E342E);
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 3;
    final archPath = Path();
    archPath.moveTo(6, h * 0.45);
    archPath.quadraticBezierTo(w / 2, -2, w - 6, h * 0.45);
    canvas.drawPath(archPath, paint);
    paint.style = PaintingStyle.fill;

    // Decorative columns on sides
    paint.color = const Color(0xFF5D4037);
    canvas.drawRect(Rect.fromLTWH(3, h * 0.4, 5, h * 0.6 - 2), paint);
    canvas.drawRect(Rect.fromLTWH(w - 8, h * 0.4, 5, h * 0.6 - 2), paint);

    // Star on door (animated)
    final starY = h * 0.32 + sin(_animTimer * 2) * 3;
    final starRotation = _animTimer * 0.5;
    canvas.save();
    canvas.translate(w / 2, starY);
    canvas.rotate(starRotation);
    _drawStar(canvas, Offset.zero, _reached ? 12 : 10, Colors.white);
    if (_reached) {
      _drawStar(canvas, Offset.zero, 6, const Color(0xFFFFD700));
    }
    canvas.restore();

    // Door knob
    paint.color = const Color(0xFFFFD700);
    canvas.drawCircle(Offset(w * 0.72, h * 0.58), 4, paint);
    paint.color = const Color(0xFFFFF176);
    canvas.drawCircle(Offset(w * 0.71, h * 0.57), 2, paint);

    // Top decoration (small flag)
    paint.color = const Color(0xFFFFD700);
    canvas.drawRect(Rect.fromLTWH(w / 2 - 1, -8, 2, 12), paint);
    final flagPath = Path();
    flagPath.moveTo(w / 2 + 1, -8);
    flagPath.lineTo(w / 2 + 12, -5 + sin(_animTimer * 3) * 1);
    flagPath.lineTo(w / 2 + 1, -2);
    flagPath.close();
    paint.color = const Color(0xFFE53935);
    canvas.drawPath(flagPath, paint);

    // Glow effect
    if (!_reached) {
      final glowOpacity = 0.08 + 0.06 * sin(_animTimer * 3);
      paint.color = const Color(0xFFFFD700).withOpacity(glowOpacity);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-6, -2, w + 12, h + 6),
          const Radius.circular(14),
        ),
        paint,
      );
    }

    // Celebration particles when reached
    if (_reached) {
      _drawCelebration(canvas, w, h);
    }

    // Light rays from door
    if (!_reached) {
      for (int i = 0; i < 5; i++) {
        final angle = _animTimer * 0.5 + i * pi * 2 / 5;
        final rayLength = 20 + sin(_animTimer * 2 + i) * 8;
        paint.color = const Color(0xFFFFD700).withOpacity(0.05);
        final rayPath = Path();
        rayPath.moveTo(w / 2, h * 0.4);
        rayPath.lineTo(
          w / 2 + cos(angle) * rayLength,
          h * 0.4 + sin(angle) * rayLength,
        );
        rayPath.lineTo(
          w / 2 + cos(angle + 0.2) * rayLength,
          h * 0.4 + sin(angle + 0.2) * rayLength,
        );
        rayPath.close();
        canvas.drawPath(rayPath, paint);
      }
    }
  }

  void _drawCelebration(Canvas canvas, double w, double h) {
    final paint = Paint();
    // Rising stars
    for (int i = 0; i < 6; i++) {
      final progress = (_celebrateTimer * 2 + i * 0.3) % 2;
      final y = h - progress * h * 1.5;
      final x = w / 2 + sin(i * 1.5 + _celebrateTimer) * w * 0.8;
      final opacity = (1.0 - progress / 2).clamp(0.0, 1.0);
      
      paint.color = [
        const Color(0xFFFFD700),
        const Color(0xFF64FFDA),
        const Color(0xFFFF4081),
        const Color(0xFF448AFF),
        const Color(0xFFFF9100),
        const Color(0xFF69F0AE),
      ][i].withOpacity(opacity * 0.7);
      
      canvas.drawCircle(Offset(x, y), 3, paint);
    }
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()..color = color;
    final path = Path();
    for (int i = 0; i < 10; i++) {
      final r = i.isEven ? radius : radius * 0.4;
      final angle = (i * pi / 5) - pi / 2;
      final x = center.dx + cos(angle) * r;
      final y = center.dy + sin(angle) * r;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }
}
