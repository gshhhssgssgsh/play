import 'dart:math';
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// Ambient particle types for different level themes
enum AmbientParticleType { leaf, snow, sparkle, sand, firefly }

/// Ambient particles that float around in the level for atmosphere
class AmbientParticle extends PositionComponent {
  final AmbientParticleType particleType;
  final double areaWidth;
  final double areaHeight;

  double _time = 0;
  double _speedX = 0;
  double _speedY = 0;
  double _amplitude = 0;
  double _frequency = 0;
  double _particleSize = 0;
  double _opacity = 0;
  late Color _color;
  final Random _random = Random();

  AmbientParticle({
    required Vector2 position,
    required this.particleType,
    required this.areaWidth,
    required this.areaHeight,
  }) : super(position: position, priority: 5);

  @override
  Future<void> onLoad() async {
    _time = _random.nextDouble() * 100;

    switch (particleType) {
      case AmbientParticleType.leaf:
        _speedX = 15 + _random.nextDouble() * 25;
        _speedY = 10 + _random.nextDouble() * 15;
        _amplitude = 20 + _random.nextDouble() * 30;
        _frequency = 0.5 + _random.nextDouble() * 1.0;
        _particleSize = 4 + _random.nextDouble() * 4;
        _opacity = 0.4 + _random.nextDouble() * 0.3;
        _color = Color.lerp(
          const Color(0xFF4CAF50),
          const Color(0xFF8BC34A),
          _random.nextDouble(),
        )!;
        break;
      case AmbientParticleType.snow:
        _speedX = 5 + _random.nextDouble() * 10;
        _speedY = 15 + _random.nextDouble() * 25;
        _amplitude = 15 + _random.nextDouble() * 20;
        _frequency = 0.3 + _random.nextDouble() * 0.5;
        _particleSize = 2 + _random.nextDouble() * 4;
        _opacity = 0.5 + _random.nextDouble() * 0.4;
        _color = Colors.white;
        break;
      case AmbientParticleType.sparkle:
        _speedX = 0;
        _speedY = 0;
        _amplitude = 5;
        _frequency = 2 + _random.nextDouble() * 2;
        _particleSize = 2 + _random.nextDouble() * 3;
        _opacity = 0.3 + _random.nextDouble() * 0.5;
        _color = Color.lerp(
          const Color(0xFF80DEEA),
          const Color(0xFFE1BEE7),
          _random.nextDouble(),
        )!;
        break;
      case AmbientParticleType.sand:
        _speedX = 20 + _random.nextDouble() * 30;
        _speedY = 2 + _random.nextDouble() * 5;
        _amplitude = 10 + _random.nextDouble() * 15;
        _frequency = 0.4 + _random.nextDouble() * 0.6;
        _particleSize = 2 + _random.nextDouble() * 2;
        _opacity = 0.2 + _random.nextDouble() * 0.2;
        _color = const Color(0xFFD4A574);
        break;
      case AmbientParticleType.firefly:
        _speedX = -5 + _random.nextDouble() * 10;
        _speedY = -3 + _random.nextDouble() * 6;
        _amplitude = 25 + _random.nextDouble() * 35;
        _frequency = 0.3 + _random.nextDouble() * 0.4;
        _particleSize = 3 + _random.nextDouble() * 2;
        _opacity = 0.0;
        _color = const Color(0xFFFFEB3B);
        break;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;

    position.x += _speedX * dt + sin(_time * _frequency) * _amplitude * dt;
    position.y += _speedY * dt + cos(_time * _frequency * 0.7) * _amplitude * 0.5 * dt;

    // Wrap around
    if (position.x > areaWidth + 50) position.x = -50;
    if (position.x < -50) position.x = areaWidth + 50;
    if (position.y > areaHeight + 50) position.y = -50;
    if (position.y < -50) position.y = areaHeight + 50;

    // Firefly pulsing
    if (particleType == AmbientParticleType.firefly) {
      _opacity = (0.3 + 0.6 * sin(_time * 2).abs()).clamp(0.0, 1.0);
    }
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..color = _color.withOpacity(_opacity);

    switch (particleType) {
      case AmbientParticleType.leaf:
        // Leaf shape
        canvas.save();
        canvas.rotate(sin(_time * _frequency) * 0.5);
        final leafPath = Path();
        leafPath.moveTo(0, -_particleSize);
        leafPath.quadraticBezierTo(_particleSize, 0, 0, _particleSize);
        leafPath.quadraticBezierTo(-_particleSize * 0.5, 0, 0, -_particleSize);
        canvas.drawPath(leafPath, paint);
        canvas.restore();
        break;
      case AmbientParticleType.snow:
        canvas.drawCircle(Offset.zero, _particleSize, paint);
        // Cross detail
        paint.strokeWidth = 0.5;
        paint.style = PaintingStyle.stroke;
        canvas.drawLine(
          Offset(-_particleSize * 0.7, 0),
          Offset(_particleSize * 0.7, 0),
          paint,
        );
        canvas.drawLine(
          Offset(0, -_particleSize * 0.7),
          Offset(0, _particleSize * 0.7),
          paint,
        );
        break;
      case AmbientParticleType.sparkle:
        final sparkleOpacity = (0.3 + 0.7 * sin(_time * _frequency).abs()).clamp(0.0, 1.0);
        paint.color = _color.withOpacity(sparkleOpacity * _opacity);
        _drawStarShape(canvas, _particleSize, paint);
        break;
      case AmbientParticleType.sand:
        canvas.drawCircle(Offset.zero, _particleSize, paint);
        break;
      case AmbientParticleType.firefly:
        // Glow
        paint.color = _color.withOpacity(_opacity * 0.3);
        canvas.drawCircle(Offset.zero, _particleSize * 3, paint);
        paint.color = _color.withOpacity(_opacity * 0.6);
        canvas.drawCircle(Offset.zero, _particleSize * 1.5, paint);
        paint.color = _color.withOpacity(_opacity);
        canvas.drawCircle(Offset.zero, _particleSize, paint);
        break;
    }
  }

  void _drawStarShape(Canvas canvas, double r, Paint paint) {
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final radius = i.isEven ? r : r * 0.3;
      final angle = (i * pi / 4) + _time;
      final x = cos(angle) * radius;
      final y = sin(angle) * radius;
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

/// Burst particles for collecting gems, dying, etc.
class BurstParticle extends PositionComponent {
  final Color color;
  final double speed;
  final double angle;
  final double lifetime;
  double particleRadius;
  final double gravity;

  double _time = 0;
  late double _vx;
  late double _vy;

  BurstParticle({
    required Vector2 position,
    required this.color,
    required this.speed,
    required this.angle,
    required this.lifetime,
    double size = 3,
    this.gravity = 0,
  }) : particleRadius = size, super(position: position, priority: 10);

  @override
  Future<void> onLoad() async {
    _vx = cos(angle) * speed;
    _vy = sin(angle) * speed;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;

    if (_time >= lifetime) {
      removeFromParent();
      return;
    }

    _vy += gravity * dt;
    position.x += _vx * dt;
    position.y += _vy * dt;

    // Slow down
    _vx *= 0.97;
    _vy *= 0.97;
  }

  @override
  void render(Canvas canvas) {
    final progress = (_time / lifetime).clamp(0.0, 1.0);
    final opacity = (1.0 - progress).clamp(0.0, 1.0);
    final currentSize = particleRadius * (1.0 - progress * 0.5);

    final paint = Paint()
      ..color = color.withOpacity(opacity);

    canvas.drawCircle(Offset.zero, currentSize, paint);

    // Inner glow
    paint.color = Colors.white.withOpacity(opacity * 0.5);
    canvas.drawCircle(Offset.zero, currentSize * 0.4, paint);
  }
}

/// Trail particle that follows a path
class TrailParticle extends PositionComponent {
  final Color color;
  final double lifetime;
  double particleSize;
  double _time = 0;

  TrailParticle({
    required Vector2 position,
    required this.color,
    this.lifetime = 0.3,
    this.particleSize = 2,
  }) : super(position: position, priority: 8);

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    if (_time >= lifetime) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final progress = (_time / lifetime).clamp(0.0, 1.0);
    final opacity = (1.0 - progress).clamp(0.0, 1.0);
    final s = particleSize * (1.0 - progress);

    final paint = Paint()
      ..color = color.withOpacity(opacity * 0.6);
    canvas.drawCircle(Offset.zero, s, paint);
  }
}
