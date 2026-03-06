import 'dart:math';
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/parallax.dart';
import 'package:flutter/material.dart';

class GameBackground extends ParallaxComponent {
  final String levelTheme;
  final double levelWidth;
  final double levelHeight;

  GameBackground({
    required this.levelTheme,
    required this.levelWidth,
    required this.levelHeight,
  }) : super(priority: -10);

  @override
  Future<void> onLoad() async {
    try {
      List<ParallaxData> layersData = [
        ParallaxImageData('bg_sky.png'),
        ParallaxImageData('bg_mountains.png'),
        ParallaxImageData('bg_trees.png'),
      ];

      parallax = await game.loadParallax(
        layersData,
        baseVelocity: Vector2(20, 0),
        velocityMultiplierDelta: Vector2(1.8, 1.0),
        repeat: ImageRepeat.repeatX,
        fill: LayerFill.height,
      );
    } catch (e) {
      debugPrint('Parallax failed to load: $e — using fallback gradient');
      // Parallax loading failed; render() will use fallback gradient
    }
  }

  @override
  void render(Canvas canvas) {
    if (parallax != null) {
      super.render(canvas);
    } else {
      // Fallback gradient background
      final rect = Rect.fromLTWH(0, 0, game.size.x, game.size.y);
      final gradient = _getThemeGradient();
      final paint = Paint()..shader = gradient.createShader(rect);
      canvas.drawRect(rect, paint);
    }
  }

  LinearGradient _getThemeGradient() {
    switch (levelTheme) {
      case 'green_fields':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF87CEEB), Color(0xFF4CAF50), Color(0xFF2E7D32)],
          stops: [0.0, 0.7, 1.0],
        );
      case 'enchanted_forest':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF1B5E20)],
          stops: [0.0, 0.5, 1.0],
        );
      case 'river_bank':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF81D4FA), Color(0xFF4FC3F7), Color(0xFF0288D1)],
          stops: [0.0, 0.6, 1.0],
        );
      case 'sunset_mountains':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFF8A65), Color(0xFFFFAB40), Color(0xFF5D4037)],
          stops: [0.0, 0.4, 1.0],
        );
      case 'crystal_caves':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A237E), Color(0xFF311B92), Color(0xFF0D0033)],
          stops: [0.0, 0.5, 1.0],
        );
      case 'desert_oasis':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF176), Color(0xFFFFCC80), Color(0xFFD4A574)],
          stops: [0.0, 0.5, 1.0],
        );
      case 'hanging_bridge':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF90CAF9), Color(0xFF455A64), Color(0xFF263238)],
          stops: [0.0, 0.6, 1.0],
        );
      case 'snow_peak':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB), Color(0xFF90CAF9)],
          stops: [0.0, 0.5, 1.0],
        );
      case 'cloud_tower':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0D47A1), Color(0xFF42A5F5), Color(0xFFE3F2FD)],
          stops: [0.0, 0.5, 1.0],
        );
      case 'jewel_temple':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF311B92), Color(0xFFFFD700), Color(0xFF5D4037)],
          stops: [0.0, 0.5, 1.0],
        );
      default:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1a1a2e), Color(0xFF16213e)],
        );
    }
  }
}
