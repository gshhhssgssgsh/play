import 'dart:math';
import 'dart:ui' as ui;
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class MovingPlatform extends PositionComponent with CollisionCallbacks {
  final double moveDistance;
  final double moveSpeed;
  final bool isVertical;
  final String theme;
  
  late Vector2 _startPosition;
  double _direction = 1;
  double _traveled = 0;
  double _chainTimer = 0;

  MovingPlatform({
    required Vector2 position,
    required Vector2 size,
    required this.moveDistance,
    required this.moveSpeed,
    this.isVertical = false,
    required this.theme,
  }) : super(position: position, size: size);

  @override
  Future<void> onLoad() async {
    _startPosition = position.clone();
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    _chainTimer += dt;
    final movement = moveSpeed * _direction * dt;
    
    if (isVertical) {
      position.y += movement;
    } else {
      position.x += movement;
    }
    
    _traveled += movement.abs();
    if (_traveled >= moveDistance) {
      _direction *= -1;
      _traveled = 0;
    }
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint();
    final w = size.x;
    final h = size.y;

    // Chain/rope above platform
    if (isVertical) {
      paint.color = const Color(0xFF616161);
      paint.strokeWidth = 2;
      canvas.drawLine(Offset(w * 0.3, -15), Offset(w * 0.3, 0), paint);
      canvas.drawLine(Offset(w * 0.7, -15), Offset(w * 0.7, 0), paint);
      // Chain links
      for (double y = -14; y < 0; y += 4) {
        paint.color = const Color(0xFF9E9E9E);
        canvas.drawCircle(Offset(w * 0.3, y), 1.5, paint);
        canvas.drawCircle(Offset(w * 0.7, y), 1.5, paint);
      }
    }
    
    // Platform body with gradient
    final bodyGradient = ui.Gradient.linear(
      Offset(0, 0),
      Offset(0, h),
      [const Color(0xFFFF8F00), const Color(0xFF795548)],
    );
    paint.shader = bodyGradient;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, w, h),
        const Radius.circular(5),
      ),
      paint,
    );
    paint.shader = null;
    
    // Top surface with goldenrod highlight
    final topGradient = ui.Gradient.linear(
      Offset(0, 0),
      Offset(0, 8),
      [const Color(0xFFFFB300), const Color(0xFFFF8F00)],
    );
    paint.shader = topGradient;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(0, 0, w, 8),
        topLeft: const Radius.circular(5),
        topRight: const Radius.circular(5),
      ),
      paint,
    );
    paint.shader = null;

    // Rivets/bolts on edges
    paint.color = const Color(0xFF5D4037);
    canvas.drawCircle(Offset(5, h / 2), 2.5, paint);
    canvas.drawCircle(Offset(w - 5, h / 2), 2.5, paint);
    paint.color = const Color(0xFFBCAAA4);
    canvas.drawCircle(Offset(5, h / 2), 1.5, paint);
    canvas.drawCircle(Offset(w - 5, h / 2), 1.5, paint);

    // Arrow indicators with animation
    final arrowOffset = sin(_chainTimer * 3) * 2;
    paint.color = Colors.white.withOpacity(0.5);
    if (isVertical) {
      // Up/down arrows
      _drawArrow(canvas, Offset(w / 2, h * 0.3 + arrowOffset), true, paint);
      _drawArrow(canvas, Offset(w / 2, h * 0.7 - arrowOffset), false, paint);
    } else {
      // Left/right arrows
      _drawArrowH(canvas, Offset(12 + arrowOffset, h / 2), true, paint);
      _drawArrowH(canvas, Offset(w - 12 - arrowOffset, h / 2), false, paint);
    }

    // Edge glow
    paint.color = const Color(0xFFFFD700).withOpacity(0.12);
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 1;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-1, -1, w + 2, h + 2),
        const Radius.circular(6),
      ),
      paint,
    );
    paint.style = PaintingStyle.fill;
  }

  void _drawArrow(Canvas canvas, Offset pos, bool up, Paint paint) {
    final path = Path();
    final dir = up ? -1.0 : 1.0;
    path.moveTo(pos.dx, pos.dy + dir * 4);
    path.lineTo(pos.dx - 4, pos.dy - dir * 2);
    path.lineTo(pos.dx + 4, pos.dy - dir * 2);
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawArrowH(Canvas canvas, Offset pos, bool left, Paint paint) {
    final path = Path();
    final dir = left ? -1.0 : 1.0;
    path.moveTo(pos.dx + dir * 4, pos.dy);
    path.lineTo(pos.dx - dir * 2, pos.dy - 4);
    path.lineTo(pos.dx - dir * 2, pos.dy + 4);
    path.close();
    canvas.drawPath(path, paint);
  }
}
