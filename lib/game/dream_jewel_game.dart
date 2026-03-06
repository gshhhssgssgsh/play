import 'dart:math';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import 'components/player.dart';
import 'components/platform_block.dart';
import 'components/enemy.dart';
import 'components/collectible.dart';
import 'components/goal.dart';
import 'components/background.dart';
import 'components/moving_platform.dart';
import 'components/particle_system.dart';
import 'components/hud_world_component.dart';
import 'levels/level_data.dart';

class DreamJewelGame extends FlameGame with HasCollisionDetection {
  final int level;
  final VoidCallback onLevelComplete;
  final VoidCallback onGameOver;

  late Player player;
  int score = 0;
  int gems = 0;
  int totalGems = 0;
  int lives = 3;
  int deaths = 0;
  double timeElapsed = 0;
  bool levelCompleted = false;
  bool gameOver = false;

  // Screen shake
  double _shakeTimer = 0;
  double _shakeIntensity = 0;
  final Random _random = Random();

  DreamJewelGame({
    required this.level,
    required this.onLevelComplete,
    required this.onGameOver,
  });

  // Controls
  bool moveLeft = false;
  bool moveRight = false;
  bool jumpPressed = false;
  bool slidePressed = false;

  @override
  Color backgroundColor() => const Color(0xFF1a1a2e);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Preload all high-res assets with error handling
    try {
      await images.loadAll([
        'player_idle.png',
        'enemy.png',
        'gem.png',
        'spike.png',
        'ground_tile.png',
        'bg_sky.png',
        'bg_mountains.png',
        'bg_trees.png'
      ]);
    } catch (e) {
      debugPrint('Warning: Some assets failed to load: $e');
    }

    final levelData = LevelDataProvider.getLevel(level);

    // Count total gems for this level
    totalGems = levelData.collectibles
        .where((c) => c.type == CollectibleType.gem)
        .length;

    // Add background to world
    world.add(GameBackground(
      levelTheme: levelData.theme,
      levelWidth: levelData.width,
      levelHeight: levelData.height,
    ));

    // Add decorative elements (trees, bushes, etc.)
    _addDecorations(levelData);

    // Add platforms to world
    for (final p in levelData.platforms) {
      world.add(PlatformBlock(
        position: Vector2(p.x, p.y),
        size: Vector2(p.width, p.height),
        theme: levelData.theme,
        platformType: p.type,
      ));
    }

    // Add moving platforms to world
    for (final mp in levelData.movingPlatforms) {
      world.add(MovingPlatform(
        position: Vector2(mp.x, mp.y),
        size: Vector2(mp.width, mp.height),
        moveDistance: mp.moveDistance,
        moveSpeed: mp.moveSpeed,
        isVertical: mp.isVertical,
        theme: levelData.theme,
      ));
    }

    // Add enemies to world
    for (final e in levelData.enemies) {
      world.add(Enemy(
        position: Vector2(e.x, e.y),
        patrolDistance: e.patrolDistance,
        speed: e.speed,
        enemyType: e.type,
      ));
    }

    // Add collectibles to world
    for (final c in levelData.collectibles) {
      world.add(Collectible(
        position: Vector2(c.x, c.y),
        collectibleType: c.type,
        onCollected: () {
          if (c.type == CollectibleType.gem) {
            gems++;
            score += 10;
            // Spawn sparkle particles
            _spawnGemParticles(Vector2(c.x, c.y));
          } else if (c.type == CollectibleType.dreamPiece) {
            score += 100;
            _spawnDreamParticles(Vector2(c.x, c.y));
          }
        },
      ));
    }

    // Add goal to world
    world.add(Goal(
      position: Vector2(levelData.goalX, levelData.goalY),
      onReached: () {
        if (!levelCompleted) {
          levelCompleted = true;
          onLevelComplete();
        }
      },
    ));

    // Add player to world
    player = Player(
      position: Vector2(levelData.startX, levelData.startY),
      onDeath: _onPlayerDeath,
    );
    world.add(player);

    // Setup camera to follow player
    camera.viewfinder.anchor = Anchor.center;
    camera.follow(player, maxSpeed: 400, horizontalOnly: false);
  }

  void _addDecorations(LevelInfo levelData) {
    // Add ambient particles based on theme
    if (levelData.theme == 'green_fields') {
      // Floating leaves
      for (int i = 0; i < 8; i++) {
        world.add(AmbientParticle(
          position: Vector2(
            _random.nextDouble() * levelData.width,
            _random.nextDouble() * 400 + 100,
          ),
          particleType: AmbientParticleType.leaf,
          areaWidth: levelData.width,
          areaHeight: levelData.height,
        ));
      }
    } else if (levelData.theme == 'snow_peak' || levelData.theme == 'cloud_tower') {
      // Snowflakes
      for (int i = 0; i < 15; i++) {
        world.add(AmbientParticle(
          position: Vector2(
            _random.nextDouble() * levelData.width,
            _random.nextDouble() * 300,
          ),
          particleType: AmbientParticleType.snow,
          areaWidth: levelData.width,
          areaHeight: levelData.height,
        ));
      }
    } else if (levelData.theme == 'crystal_caves') {
      // Crystal sparkles
      for (int i = 0; i < 10; i++) {
        world.add(AmbientParticle(
          position: Vector2(
            _random.nextDouble() * levelData.width,
            _random.nextDouble() * 500 + 100,
          ),
          particleType: AmbientParticleType.sparkle,
          areaWidth: levelData.width,
          areaHeight: levelData.height,
        ));
      }
    } else if (levelData.theme == 'desert_oasis') {
      // Sand particles
      for (int i = 0; i < 6; i++) {
        world.add(AmbientParticle(
          position: Vector2(
            _random.nextDouble() * levelData.width,
            _random.nextDouble() * 300 + 200,
          ),
          particleType: AmbientParticleType.sand,
          areaWidth: levelData.width,
          areaHeight: levelData.height,
        ));
      }
    } else if (levelData.theme == 'enchanted_forest') {
      // Fireflies
      for (int i = 0; i < 12; i++) {
        world.add(AmbientParticle(
          position: Vector2(
            _random.nextDouble() * levelData.width,
            _random.nextDouble() * 400 + 100,
          ),
          particleType: AmbientParticleType.firefly,
          areaWidth: levelData.width,
          areaHeight: levelData.height,
        ));
      }
    }
  }

  void _spawnGemParticles(Vector2 pos) {
    for (int i = 0; i < 6; i++) {
      world.add(BurstParticle(
        position: pos.clone(),
        color: const Color(0xFF64FFDA),
        speed: 80 + _random.nextDouble() * 60,
        angle: _random.nextDouble() * 2 * pi,
        lifetime: 0.4 + _random.nextDouble() * 0.3,
      ));
    }
  }

  void _spawnDreamParticles(Vector2 pos) {
    for (int i = 0; i < 12; i++) {
      world.add(BurstParticle(
        position: pos.clone(),
        color: const Color(0xFFFFD700),
        speed: 100 + _random.nextDouble() * 80,
        angle: _random.nextDouble() * 2 * pi,
        lifetime: 0.5 + _random.nextDouble() * 0.4,
        size: 4 + _random.nextDouble() * 3,
      ));
    }
  }

  void triggerScreenShake(double intensity, double duration) {
    _shakeIntensity = intensity;
    _shakeTimer = duration;
  }

  void _onPlayerDeath() {
    deaths++;
    triggerScreenShake(6.0, 0.3);

    // Spawn death particles
    for (int i = 0; i < 10; i++) {
      world.add(BurstParticle(
        position: player.position.clone(),
        color: const Color(0xFFE53935),
        speed: 100 + _random.nextDouble() * 80,
        angle: _random.nextDouble() * 2 * pi,
        lifetime: 0.5 + _random.nextDouble() * 0.3,
        size: 3 + _random.nextDouble() * 3,
      ));
    }

    final levelData = LevelDataProvider.getLevel(level);
    player.respawn(Vector2(levelData.startX, levelData.startY));
  }

  void spawnRunDust(Vector2 pos) {
    for (int i = 0; i < 3; i++) {
      world.add(BurstParticle(
        position: pos.clone(),
        color: const Color(0x88BBBBBB),
        speed: 20 + _random.nextDouble() * 30,
        angle: pi + _random.nextDouble() * pi,
        lifetime: 0.2 + _random.nextDouble() * 0.2,
        size: 2 + _random.nextDouble() * 2,
        gravity: -30,
      ));
    }
  }

  void spawnJumpParticles(Vector2 pos) {
    for (int i = 0; i < 5; i++) {
      world.add(BurstParticle(
        position: pos.clone(),
        color: const Color(0xAAFFD700),
        speed: 40 + _random.nextDouble() * 40,
        angle: pi * 0.5 + (_random.nextDouble() - 0.5) * pi * 0.8,
        lifetime: 0.3 + _random.nextDouble() * 0.2,
        size: 2 + _random.nextDouble() * 2,
      ));
    }
  }

  void spawnLandParticles(Vector2 pos) {
    for (int i = 0; i < 4; i++) {
      world.add(BurstParticle(
        position: pos.clone(),
        color: const Color(0x88AAAAAA),
        speed: 30 + _random.nextDouble() * 40,
        angle: pi + _random.nextDouble() * pi,
        lifetime: 0.2 + _random.nextDouble() * 0.15,
        size: 2 + _random.nextDouble() * 2,
        gravity: -20,
      ));
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (levelCompleted || gameOver) return;
    timeElapsed += dt;

    // Screen shake
    if (_shakeTimer > 0) {
      _shakeTimer -= dt;
      final offsetX = (_random.nextDouble() - 0.5) * 2 * _shakeIntensity;
      final offsetY = (_random.nextDouble() - 0.5) * 2 * _shakeIntensity;
      camera.viewfinder.position = player.position + Vector2(offsetX, offsetY);
    }

    // Handle player movement based on controls
    if (moveLeft) {
      player.moveHorizontal(-1);
    } else if (moveRight) {
      player.moveHorizontal(1);
    } else {
      player.moveHorizontal(0);
    }

    if (jumpPressed) {
      player.jump();
      jumpPressed = false;
    }

    if (slidePressed) {
      player.slide();
      slidePressed = false;
    }

    // Check if player fell off the map
    if (player.position.y > 1500) {
      _onPlayerDeath();
    }
  }
}
