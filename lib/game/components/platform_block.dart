import 'dart:math';
import 'dart:ui' as ui;
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flutter/material.dart';

enum PlatformType { ground, grass, stone, ice, sand, crystal, wood, cloud }

class PlatformBlock extends PositionComponent with CollisionCallbacks {
  final String theme;
  final PlatformType platformType;
  Sprite? groundSprite;

  PlatformBlock({
    required Vector2 position,
    required Vector2 size,
    required this.theme,
    this.platformType = PlatformType.grass,
  }) : super(position: position, size: size);

  @override
  Future<void> onLoad() async {
    try {
      groundSprite = Sprite(Flame.images.fromCache('ground_tile.png'));
    } catch (e) {
      // Fallback if image not loaded
    }
    add(RectangleHitbox());
  }

  Color get _topColor {
    switch (platformType) {
      case PlatformType.grass:
      case PlatformType.ground:
        return const Color(0xFF4CAF50);
      case PlatformType.stone:
        return const Color(0xFF78909C);
      case PlatformType.ice:
        return const Color(0xFF80DEEA);
      case PlatformType.sand:
        return const Color(0xFFFFCC80);
      case PlatformType.crystal:
        return const Color(0xFFCE93D8);
      case PlatformType.wood:
        return const Color(0xFFA1887F);
      case PlatformType.cloud:
        return const Color(0xFFE0E0E0);
    }
  }

  Color get _bodyColor {
    switch (platformType) {
      case PlatformType.grass:
      case PlatformType.ground:
        return const Color(0xFF5D4037);
      case PlatformType.stone:
        return const Color(0xFF455A64);
      case PlatformType.ice:
        return const Color(0xFF4DD0E1);
      case PlatformType.sand:
        return const Color(0xFFD4A574);
      case PlatformType.crystal:
        return const Color(0xFF7B1FA2);
      case PlatformType.wood:
        return const Color(0xFF6D4C41);
      case PlatformType.cloud:
        return const Color(0xFFBDBDBD);
    }
  }

  Color get _darkColor {
    switch (platformType) {
      case PlatformType.grass:
      case PlatformType.ground:
        return const Color(0xFF3E2723);
      case PlatformType.stone:
        return const Color(0xFF263238);
      case PlatformType.ice:
        return const Color(0xFF00838F);
      case PlatformType.sand:
        return const Color(0xFFBF8040);
      case PlatformType.crystal:
        return const Color(0xFF4A148C);
      case PlatformType.wood:
        return const Color(0xFF4E342E);
      case PlatformType.cloud:
        return const Color(0xFF9E9E9E);
    }
  }

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final paint = Paint();

    // Main body with gradient
    final bodyGradient = ui.Gradient.linear(
      Offset(0, 0),
      Offset(0, h),
      [_bodyColor, _darkColor],
    );
    paint.shader = bodyGradient;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, w, h),
        const Radius.circular(3),
      ),
      paint,
    );
    paint.shader = null;

    // Top grass/surface layer with rounded top
    final topHeight = (h * 0.3).clamp(6.0, 14.0);
    final topGradient = ui.Gradient.linear(
      Offset(0, 0),
      Offset(0, topHeight),
      [_topColor, _bodyColor],
    );
    paint.shader = topGradient;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(0, 0, w, topHeight),
        topLeft: const Radius.circular(4),
        topRight: const Radius.circular(4),
      ),
      paint,
    );
    paint.shader = null;

    // Texture details
    if (platformType == PlatformType.grass || platformType == PlatformType.ground) {
      _drawGrassDetails(canvas, w, topHeight);
      _drawDirtTexture(canvas, w, h, topHeight);
    } else if (platformType == PlatformType.ice) {
      _drawIceShine(canvas, w, h);
    } else if (platformType == PlatformType.crystal) {
      _drawCrystalShine(canvas, w, h);
    } else if (platformType == PlatformType.wood) {
      _drawWoodGrain(canvas, w, h);
    } else if (platformType == PlatformType.cloud) {
      _drawCloudPuffs(canvas, w, h);
    } else if (platformType == PlatformType.sand) {
      _drawSandTexture(canvas, w, h);
    } else if (platformType == PlatformType.stone) {
      _drawStoneTexture(canvas, w, h);
    }

    // Edge highlight (top)
    paint.color = Colors.white.withOpacity(0.15);
    paint.strokeWidth = 1;
    paint.style = PaintingStyle.stroke;
    canvas.drawLine(Offset(2, 1), Offset(w - 2, 1), paint);
    paint.style = PaintingStyle.fill;

    // Bottom shadow
    paint.color = Colors.black.withOpacity(0.2);
    canvas.drawRect(Rect.fromLTWH(0, h - 2, w, 2), paint);
  }

  void _drawGrassDetails(Canvas canvas, double w, double topHeight) {
    final paint = Paint()..color = const Color(0xFF66BB6A);
    final rng = Random(position.x.toInt() + position.y.toInt());
    
    // Grass blades
    for (double x = 3; x < w - 3; x += 6 + rng.nextDouble() * 8) {
      final bladeHeight = 4 + rng.nextDouble() * 6;
      final lean = (rng.nextDouble() - 0.5) * 4;
      
      paint.color = Color.lerp(
        const Color(0xFF4CAF50),
        const Color(0xFF81C784),
        rng.nextDouble(),
      )!.withOpacity(0.8);
      
      final path = Path();
      path.moveTo(x, topHeight * 0.5);
      path.quadraticBezierTo(
        x + lean, -bladeHeight * 0.5,
        x + lean * 1.5, -bladeHeight,
      );
      path.quadraticBezierTo(
        x + lean * 0.5 + 1.5, -bladeHeight * 0.3,
        x + 2, topHeight * 0.5,
      );
      canvas.drawPath(path, paint);
    }
  }

  void _drawDirtTexture(Canvas canvas, double w, double h, double topHeight) {
    final paint = Paint();
    final rng = Random(position.x.toInt() * 7 + position.y.toInt() * 3);
    
    // Small rocks/dots
    for (int i = 0; i < (w / 15).floor(); i++) {
      final x = rng.nextDouble() * (w - 6) + 3;
      final y = topHeight + rng.nextDouble() * (h - topHeight - 4) + 2;
      final r = 1.0 + rng.nextDouble() * 2;
      paint.color = Colors.black.withOpacity(0.1 + rng.nextDouble() * 0.1);
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  void _drawIceShine(Canvas canvas, double w, double h) {
    final paint = Paint()..color = Colors.white.withOpacity(0.25);
    
    // Shine streaks
    canvas.drawRect(Rect.fromLTWH(w * 0.1, 3, w * 0.25, 2), paint);
    canvas.drawRect(Rect.fromLTWH(w * 0.5, 5, w * 0.15, 1.5), paint);
    canvas.drawRect(Rect.fromLTWH(w * 0.75, 2, w * 0.1, 2), paint);

    // Frost edge
    paint.color = Colors.white.withOpacity(0.1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(1, 1, w - 2, h - 2),
        const Radius.circular(3),
      ),
      paint,
    );
  }

  void _drawCrystalShine(Canvas canvas, double w, double h) {
    final paint = Paint();
    
    // Crystal facets
    paint.color = Colors.white.withOpacity(0.2);
    final rng = Random(position.x.toInt());
    for (int i = 0; i < 3; i++) {
      final x = rng.nextDouble() * w;
      final sparkleSize = 3 + rng.nextDouble() * 4;
      _drawSparkle(canvas, Offset(x, h * 0.4), sparkleSize, paint);
    }

    // Glow
    paint.color = const Color(0xFFE1BEE7).withOpacity(0.15);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-2, -2, w + 4, h + 4),
        const Radius.circular(5),
      ),
      paint,
    );
  }

  void _drawSparkle(Canvas canvas, Offset center, double size, Paint paint) {
    canvas.drawLine(
      Offset(center.dx - size, center.dy),
      Offset(center.dx + size, center.dy),
      paint..strokeWidth = 1,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - size),
      Offset(center.dx, center.dy + size),
      paint,
    );
  }

  void _drawWoodGrain(Canvas canvas, double w, double h) {
    final paint = Paint()
      ..color = const Color(0xFF5D4037).withOpacity(0.3)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    
    for (double y = 4; y < h; y += 5) {
      canvas.drawLine(Offset(0, y), Offset(w, y + 1), paint);
    }

    // Nail/bolt dots
    paint.style = PaintingStyle.fill;
    paint.color = const Color(0xFF3E2723);
    canvas.drawCircle(Offset(6, h / 2), 2, paint);
    canvas.drawCircle(Offset(w - 6, h / 2), 2, paint);
  }

  void _drawCloudPuffs(Canvas canvas, double w, double h) {
    final paint = Paint()..color = Colors.white.withOpacity(0.3);
    
    // Puffy cloud shapes
    final puffSize = h * 0.6;
    for (double x = puffSize; x < w; x += puffSize * 1.2) {
      canvas.drawCircle(Offset(x, h * 0.3), puffSize * 0.5, paint);
    }
    
    // Top highlight
    paint.color = Colors.white.withOpacity(0.15);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(2, 1, w - 4, 3),
        const Radius.circular(2),
      ),
      paint,
    );
  }

  void _drawSandTexture(Canvas canvas, double w, double h) {
    final paint = Paint();
    final rng = Random(position.x.toInt() * 7);
    
    // Sand specks
    for (int i = 0; i < (w / 8).floor(); i++) {
      final x = rng.nextDouble() * w;
      final y = rng.nextDouble() * h;
      paint.color = const Color(0xFFE8C87A).withOpacity(0.3);
      canvas.drawCircle(Offset(x, y), 0.5 + rng.nextDouble(), paint);
    }

    // Wave pattern on top
    paint.color = _topColor.withOpacity(0.4);
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 1;
    final wavePath = Path();
    wavePath.moveTo(0, 4);
    for (double x = 0; x < w; x += 10) {
      wavePath.quadraticBezierTo(x + 5, 1, x + 10, 4);
    }
    canvas.drawPath(wavePath, paint);
    paint.style = PaintingStyle.fill;
  }

  void _drawStoneTexture(Canvas canvas, double w, double h) {
    final paint = Paint();
    final rng = Random(position.x.toInt() * 13);
    
    // Crack lines
    paint.color = const Color(0xFF37474F).withOpacity(0.3);
    paint.strokeWidth = 1;
    paint.style = PaintingStyle.stroke;
    for (int i = 0; i < 2; i++) {
      final startX = rng.nextDouble() * w;
      final startY = rng.nextDouble() * h * 0.5 + h * 0.3;
      final path = Path();
      path.moveTo(startX, startY);
      path.lineTo(startX + 5 + rng.nextDouble() * 10, startY + rng.nextDouble() * 5);
      path.lineTo(startX + rng.nextDouble() * 8, startY + 5 + rng.nextDouble() * 5);
      canvas.drawPath(path, paint);
    }
    paint.style = PaintingStyle.fill;
  }
}
