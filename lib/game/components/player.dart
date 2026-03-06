import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flutter/material.dart';
import 'platform_block.dart';
import 'moving_platform.dart';
import 'enemy.dart';
import '../dream_jewel_game.dart';

enum PlayerState { idle, running, jumping, falling, sliding, wallSlide }

class Player extends PositionComponent with CollisionCallbacks, HasGameReference<DreamJewelGame> {
  static const double _moveSpeed = 280.0;
  static const double _dashSpeed = 520.0;
  static const double _jumpForce = -500.0;
  static const double _gravity = 1150.0;
  static const double _maxFallSpeed = 650.0;
  static const double _coyoteTime = 0.1; // Grace period after leaving platform
  static const double _jumpBufferTime = 0.15; // Buffer for early jump input

  final VoidCallback onDeath;
  
  Vector2 velocity = Vector2.zero();
  bool isOnGround = false;
  int _jumpCount = 0;
  bool isDead = false;
  double horizontalInput = 0;
  bool facingRight = true;
  bool isSliding = false;
  double _slideTimer = 0;
  PlayerState playerState = PlayerState.idle;
  double _animTimer = 0;
  int _animFrame = 0;
  double _invincibleTimer = 0;
  bool _isInvincible = false;
  double _breathTimer = 0;
  double _coyoteTimer = 0;
  double _jumpBufferTimer = 0;
  double _dustTimer = 0;
  bool _wasOnGround = false;
  double _trailTimer = 0;

  // Visual enhancements
  double _squashStretch = 1.0;
  double _targetSquash = 1.0;
  double _eyeBlinkTimer = 0;
  bool _isBlinking = false;

  late SpriteComponent spriteComponent;

  Player({
    required Vector2 position,
    required this.onDeath,
  }) : super(
          position: position,
          size: Vector2(60, 78),
          anchor: Anchor.bottomCenter,
        );

  @override
  Future<void> onLoad() async {
    try {
      final sprite = Sprite(Flame.images.fromCache('player_idle.png'));
      spriteComponent = SpriteComponent(
        sprite: sprite,
        size: Vector2(60, 78),
        position: Vector2(30, 39),
        anchor: Anchor.center,
      );
      add(spriteComponent);
    } catch (e) {
      debugPrint('Player sprite failed to load: $e');
      // Create a placeholder sprite component
      spriteComponent = SpriteComponent(
        size: Vector2(60, 78),
        position: Vector2(30, 39),
        anchor: Anchor.center,
      );
      add(spriteComponent);
    }

    add(RectangleHitbox(
      size: Vector2(40, 72),
      position: Vector2(10, 4),
    ));
  }

  void moveHorizontal(double direction) {
    horizontalInput = direction;
  }

  void jump() {
    if (isDead) return;
    
    // Jump buffer - store the input
    _jumpBufferTimer = _jumpBufferTime;
    
    _tryJump();
  }

  void _tryJump() {
    if (isDead) return;
    
    // Can jump if on ground, in coyote time, or double jump
    bool canJump = isOnGround || _coyoteTimer > 0 || _jumpCount < 2;
    
    if (canJump && _jumpBufferTimer > 0) {
      velocity.y = _jumpForce;
      isOnGround = false;
      _coyoteTimer = 0;
      _jumpBufferTimer = 0;
      _jumpCount++;
      playerState = PlayerState.jumping;
      
      // Squash & stretch
      _targetSquash = 0.75;
      
      // Jump particles
      game.spawnJumpParticles(position.clone());
    }
  }

  void slide() {
    if (!isDead && isOnGround && horizontalInput.abs() > 0 && !isSliding) {
      isSliding = true;
      _slideTimer = 0.4;
      _targetSquash = 0.6;
    }
  }

  void respawn(Vector2 pos) {
    position = pos.clone()..y -= 10;
    velocity = Vector2.zero();
    isDead = false;
    _isInvincible = true;
    _invincibleTimer = 2.0;
    _jumpCount = 0;
    isSliding = false;
    _coyoteTimer = 0;
    _jumpBufferTimer = 0;
  }

  void die() {
    if (!isDead && !_isInvincible) {
      isDead = true;
      velocity.y = _jumpForce * 0.6;
      Future.delayed(const Duration(milliseconds: 600), () {
        onDeath();
      });
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _breathTimer += dt;

    // Squash & stretch interpolation
    _squashStretch += (_targetSquash - _squashStretch) * 10 * dt;
    if ((_squashStretch - 1.0).abs() < 0.02) _squashStretch = 1.0;
    _targetSquash += (1.0 - _targetSquash) * 5 * dt;

    // Eye blink
    _eyeBlinkTimer += dt;
    if (!_isBlinking && _eyeBlinkTimer > 3 + math.Random().nextDouble() * 2) {
      _isBlinking = true;
      _eyeBlinkTimer = 0;
    }
    if (_isBlinking && _eyeBlinkTimer > 0.15) {
      _isBlinking = false;
      _eyeBlinkTimer = 0;
    }

    if (isDead) {
      velocity.y += _gravity * dt;
      position += velocity * dt;
      return;
    }

    // Invincibility timer
    if (_isInvincible) {
      _invincibleTimer -= dt;
      if (_invincibleTimer <= 0) {
        _isInvincible = false;
      }
    }

    // Coyote time
    if (_wasOnGround && !isOnGround && velocity.y >= 0 && _jumpCount == 0) {
      _coyoteTimer = _coyoteTime;
    }
    if (_coyoteTimer > 0) {
      _coyoteTimer -= dt;
    }

    // Jump buffer
    if (_jumpBufferTimer > 0) {
      _jumpBufferTimer -= dt;
      _tryJump();
    }

    // Horizontal movement
    if (isSliding) {
      _slideTimer -= dt;
      velocity.x = facingRight ? _dashSpeed : -_dashSpeed;
      if (_slideTimer <= 0) {
        isSliding = false;
      }
    } else {
      velocity.x = horizontalInput * _moveSpeed;
      if (horizontalInput > 0) facingRight = true;
      if (horizontalInput < 0) facingRight = false;
    }

    // Gravity
    velocity.y += _gravity * dt;
    if (velocity.y > _maxFallSpeed) velocity.y = _maxFallSpeed;

    // Update position
    position.x += velocity.x * dt;
    position.y += velocity.y * dt;

    // Sprite flipping
    if (facingRight && spriteComponent.scale.x < 0) {
      spriteComponent.flipHorizontally();
    } else if (!facingRight && spriteComponent.scale.x > 0) {
      spriteComponent.flipHorizontally();
    }

    // State machine
    if (isSliding) {
      playerState = PlayerState.sliding;
    } else if (!isOnGround) {
      playerState = velocity.y < 0 ? PlayerState.jumping : PlayerState.falling;
    } else if (horizontalInput.abs() > 0.1) {
      playerState = PlayerState.running;
    } else {
      playerState = PlayerState.idle;
    }

    // Apply squash/stretch to sprite
    spriteComponent.scale = Vector2(
      facingRight ? _squashStretch : -_squashStretch,
      2.0 - _squashStretch, // Inverse stretch
    );

    // Animation timer
    _animTimer += dt;
    if (_animTimer > 0.12) {
      _animTimer = 0;
      _animFrame = (_animFrame + 1) % 4;
    }

    // Run dust particles
    if (isOnGround && horizontalInput.abs() > 0.1) {
      _dustTimer += dt;
      if (_dustTimer > 0.12) {
        _dustTimer = 0;
        game.spawnRunDust(position.clone());
      }
    }

    // Landing effect
    if (isOnGround && !_wasOnGround) {
      _targetSquash = 1.3; // Squash on landing
      game.spawnLandParticles(position.clone());
    }

    _wasOnGround = isOnGround;

    // Reset ground state
    isOnGround = false;
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (isDead) return;

    if (other is PlatformBlock || other is MovingPlatform) {
      _handlePlatformCollision(other, intersectionPoints);
    } else if (other is Enemy) {
      _handleEnemyCollision(other, intersectionPoints);
    }
  }

  void _handlePlatformCollision(PositionComponent platform, Set<Vector2> points) {
    if (points.length < 2) return;
    final platformRect = platform.toRect();
    final playerRect = toRect();

    final overlapBottom = playerRect.bottom - platformRect.top;
    final overlapTop = platformRect.bottom - playerRect.top;
    final overlapLeft = playerRect.right - platformRect.left;
    final overlapRight = platformRect.right - playerRect.left;

    final minOverlap = [overlapBottom, overlapTop, overlapLeft, overlapRight]
        .reduce((a, b) => a < b ? a : b);

    if (minOverlap == overlapBottom && velocity.y > 0) {
      position.y = platformRect.top;
      velocity.y = 0;
      isOnGround = true;
      _jumpCount = 0;
    } else if (minOverlap == overlapTop && velocity.y < 0) {
      position.y = platformRect.bottom + size.y;
      velocity.y = 0;
    } else if (minOverlap == overlapLeft) {
      position.x = platformRect.left - size.x / 2 + 10;
      velocity.x = 0;
    } else if (minOverlap == overlapRight) {
      position.x = platformRect.right + size.x / 2 - 10;
      velocity.x = 0;
    }
  }

  void _handleEnemyCollision(Enemy enemy, Set<Vector2> points) {
    if (enemy.isDead) return;
    
    final playerBottom = position.y;
    final enemyTop = enemy.position.y - enemy.size.y;
    
    if (velocity.y > 0 && playerBottom < enemyTop + 25) {
      if (enemy.enemyType == EnemyType.spike) {
        die();
        return;
      }
      enemy.stomp();
      velocity.y = _jumpForce * 0.5;
      _targetSquash = 0.7;

      // Stomp particles
      game.triggerScreenShake(3.0, 0.15);
    } else {
      die();
    }
  }

  @override
  void render(Canvas canvas) {
    // Don't render while blinking during invincibility
    if (_isInvincible && (_invincibleTimer * 10).toInt() % 2 == 0) {
      spriteComponent.setOpacity(0.0);
    } else {
      spriteComponent.setOpacity(1.0);
    }

    final paint = Paint();
    final w = size.x;
    final h = size.y;

    // Draw shadow on ground
    if (isOnGround || playerState == PlayerState.running || playerState == PlayerState.idle) {
      paint.color = Colors.black.withOpacity(0.3);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(w / 2, h + 2), width: 40, height: 10),
        paint,
      );
    }

    // Draw name above character
    _drawName(canvas, w);

    // Slide trail effect
    if (isSliding) {
      paint.color = const Color(0xFF64FFDA).withOpacity(0.15);
      for (int i = 1; i <= 3; i++) {
        final trailX = facingRight ? -i * 12.0 : i * 12.0;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w / 2 + trailX, h / 2),
            width: 30 - i * 5,
            height: 50 - i * 8,
          ),
          paint,
        );
      }
    }
  }

  void _drawName(Canvas canvas, double w) {
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'عادل',
        style: TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(color: Colors.black87, blurRadius: 3, offset: Offset(1, 1)),
            Shadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 0)),
          ],
        ),
      ),
      textDirection: TextDirection.rtl,
    );
    textPainter.layout();

    // Background pill behind name
    final nameW = textPainter.width + 12;
    final nameX = (w - nameW) / 2;
    final bgPaint = Paint()..color = const Color(0xCC000000);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(nameX, -18, nameW, 16),
        const Radius.circular(8),
      ),
      bgPaint,
    );

    textPainter.paint(canvas, Offset((w - textPainter.width) / 2, -17));
  }
}
