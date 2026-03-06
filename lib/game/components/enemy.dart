import 'dart:ui' as ui;
import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flutter/material.dart';
import '../dream_jewel_game.dart';

enum EnemyType { walker, jumper, spike }

class Enemy extends PositionComponent with HasGameReference<DreamJewelGame>, CollisionCallbacks {
  final double patrolDistance;
  final double speed;
  final EnemyType enemyType;

  double _direction = 1;
  double _traveled = 0;
  bool isDead = false;
  double _deathTimer = 0;
  double _animTimer = 0;
  double _bounceTimer = 0;

  late SpriteComponent spriteComponent;

  Enemy({
    required Vector2 position,
    required this.patrolDistance,
    required this.speed,
    this.enemyType = EnemyType.walker,
  }) : super(
          position: position,
          size: Vector2(36, 36),
          anchor: Anchor.bottomCenter,
        );

  @override
  Future<void> onLoad() async {
    try {
      final spriteName = enemyType == EnemyType.spike ? 'spike.png' : 'enemy.png';
      final sprite = Sprite(Flame.images.fromCache(spriteName));
      
      Vector2 spriteSize = enemyType == EnemyType.spike ? Vector2(36, 36) : Vector2(48, 48);

      spriteComponent = SpriteComponent(
        sprite: sprite,
        size: spriteSize,
        position: Vector2(18, 18),
        anchor: Anchor.center,
      );
      add(spriteComponent);
    } catch (e) {
      // Fallback placeholder
      spriteComponent = SpriteComponent(
        size: Vector2(36, 36),
        position: Vector2(18, 18),
        anchor: Anchor.center,
      );
      add(spriteComponent);
    }

    add(RectangleHitbox(
      size: Vector2(28, 32),
      position: Vector2(4, 2),
    ));
  }

  void stomp() {
    isDead = true;
    _deathTimer = 0.5;
    // Particles
    game.triggerScreenShake(3, 0.12);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _animTimer += dt;

    if (isDead) {
      _deathTimer -= dt;
      if (_deathTimer <= 0) {
        removeFromParent();
      }
      return;
    }

    // Bounce animation for walkers
    if (enemyType != EnemyType.spike) {
      _bounceTimer += dt * 6;
    }

    // Move
    if (enemyType != EnemyType.spike) {
      final movement = speed * _direction * dt;
      position.x += movement;
      _traveled += movement.abs();

      if (_traveled >= patrolDistance) {
        _direction *= -1;
        _traveled = 0;
      }

      // Sprite flipping direction
      final facingRight = _direction > 0;
      if (facingRight && spriteComponent.scale.x > 0) {
        spriteComponent.flipHorizontally();
      } else if (!facingRight && spriteComponent.scale.x < 0) {
        spriteComponent.flipHorizontally();
      }
    }
  }

  @override
  void render(Canvas canvas) {
    if (isDead) {
      spriteComponent.setOpacity(0.0);
      // Death squish animation
      final progress = (1 - _deathTimer / 0.5).clamp(0.0, 1.0);
      final squishY = 8.0 * (1 - progress);
      final expandX = size.x * (1 + progress * 0.3);
      
      final paint = Paint()..color = const Color(0xFFE53935).withOpacity(0.6 * (1 - progress));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(size.x / 2, size.y - squishY / 2),
            width: expandX - 8,
            height: squishY,
          ),
          const Radius.circular(4),
        ),
        paint,
      );

      // Star particles on death
      paint.color = Colors.yellow.withOpacity(0.5 * (1 - progress));
      for (int i = 0; i < 3; i++) {
        final angle = progress * pi * 2 + i * pi * 2 / 3;
        final dist = progress * 25;
        canvas.drawCircle(
          Offset(
            size.x / 2 + cos(angle) * dist,
            size.y / 2 + sin(angle) * dist,
          ),
          2,
          paint,
        );
      }
      return;
    } else {
      spriteComponent.setOpacity(1.0);
    }

    // Bounce effect for walking enemies
    if (enemyType != EnemyType.spike) {
      final bounceY = sin(_bounceTimer).abs() * 3;
      spriteComponent.position = Vector2(18, 18 - bounceY);
    }

    // Danger indicator for spikes
    if (enemyType == EnemyType.spike) {
      final glowOpacity = 0.1 + 0.1 * sin(_animTimer * 3).abs();
      final paint = Paint()..color = Colors.red.withOpacity(glowOpacity);
      canvas.drawCircle(
        Offset(size.x / 2, size.y / 2),
        size.x * 0.7,
        paint,
      );
    }

    // Shadow
    final shadowPaint = Paint()..color = Colors.black.withOpacity(0.2);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.x / 2, size.y + 1),
        width: 24,
        height: 6,
      ),
      shadowPaint,
    );
  }
}
