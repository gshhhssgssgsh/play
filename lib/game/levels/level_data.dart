import '../components/collectible.dart';
import '../components/platform_block.dart';
import '../components/enemy.dart';

class PlatformData {
  final double x, y, width, height;
  final PlatformType type;
  PlatformData(this.x, this.y, this.width, this.height, {this.type = PlatformType.grass});
}

class MovingPlatformData {
  final double x, y, width, height, moveDistance, moveSpeed;
  final bool isVertical;
  MovingPlatformData(this.x, this.y, this.width, this.height, this.moveDistance, this.moveSpeed, {this.isVertical = false});
}

class EnemyData {
  final double x, y, patrolDistance, speed;
  final EnemyType type;
  EnemyData(this.x, this.y, this.patrolDistance, this.speed, {this.type = EnemyType.walker});
}

class CollectibleData {
  final double x, y;
  final CollectibleType type;
  CollectibleData(this.x, this.y, {this.type = CollectibleType.gem});
}

class LevelInfo {
  final String theme;
  final double width, height;
  final double startX, startY;
  final double goalX, goalY;
  final List<PlatformData> platforms;
  final List<MovingPlatformData> movingPlatforms;
  final List<EnemyData> enemies;
  final List<CollectibleData> collectibles;

  LevelInfo({
    required this.theme,
    required this.width,
    required this.height,
    required this.startX,
    required this.startY,
    required this.goalX,
    required this.goalY,
    required this.platforms,
    this.movingPlatforms = const [],
    this.enemies = const [],
    required this.collectibles,
  });
}

class LevelDataProvider {
  static LevelInfo getLevel(int level) {
    switch (level) {
      case 1: return _level1();
      case 2: return _level2();
      case 3: return _level3();
      case 4: return _level4();
      case 5: return _level5();
      case 6: return _level6();
      case 7: return _level7();
      case 8: return _level8();
      case 9: return _level9();
      case 10: return _level10();
      default: return _level1();
    }
  }

  // ========== Level 1: الحقول الخضراء (Green Fields) ==========
  // Easy intro - learn basics
  static LevelInfo _level1() {
    return LevelInfo(
      theme: 'green_fields',
      width: 4000,
      height: 800,
      startX: 80,
      startY: 500,
      goalX: 3800,
      goalY: 500,
      platforms: [
        // Ground segments with pits
        PlatformData(0, 550, 600, 40),
        PlatformData(750, 550, 500, 40),
        PlatformData(1400, 600, 400, 40), // slightly lower
        PlatformData(1950, 500, 200, 40), // higher island
        PlatformData(2300, 550, 600, 40), 
        PlatformData(3100, 550, 800, 40),
        
        // Floating steps
        PlatformData(620, 450, 100, 25), // Over first pit
        PlatformData(1280, 500, 80, 25), // Step down
        PlatformData(2180, 450, 80, 25), // Step down to next large ground
        PlatformData(2950, 450, 100, 25), // Over last pit
      ],
      enemies: [
        // Walkers
        EnemyData(400, 550, 150, 50),
        EnemyData(900, 550, 200, 60),
        EnemyData(1600, 600, 150, 55),
        EnemyData(2500, 550, 250, 65),
        EnemyData(3400, 550, 200, 50),
        
        // Spikes (static hazard)
        EnemyData(1500, 600, 0, 0, type: EnemyType.spike),
        EnemyData(2400, 550, 0, 0, type: EnemyType.spike),
        EnemyData(2700, 550, 0, 0, type: EnemyType.spike),
        EnemyData(3200, 550, 0, 0, type: EnemyType.spike),
        EnemyData(3600, 550, 0, 0, type: EnemyType.spike),
      ],
      collectibles: [
        CollectibleData(300, 520),          // Gem 1: Easy
        CollectibleData(620, 390),          // Gem 2: On step over pit
        CollectibleData(1600, 570),         // Gem 3: Among enemies 
        CollectibleData(2050, 470),         // Gem 4: High island
        CollectibleData(2950, 390),         // Gem 5: Near end pit
        // The goal automatically gives completion star conceptually
      ],
    );
  }

  // ========== Level 2: الغابة المسحورة (Enchanted Forest) ==========
  static LevelInfo _level2() {
    return LevelInfo(
      theme: 'enchanted_forest',
      width: 3500,
      height: 800,
      startX: 80,
      startY: 500,
      goalX: 3300,
      goalY: 500,
      platforms: [
        PlatformData(0, 550, 300, 40),
        PlatformData(370, 500, 150, 30),
        PlatformData(580, 450, 150, 30),
        PlatformData(780, 500, 200, 40),
        PlatformData(1050, 550, 250, 40),
        PlatformData(1350, 480, 120, 30),
        PlatformData(1530, 420, 120, 30),
        PlatformData(1700, 480, 150, 30),
        PlatformData(1900, 550, 300, 40),
        PlatformData(2250, 500, 150, 30),
        PlatformData(2450, 450, 150, 30),
        PlatformData(2650, 500, 150, 30),
        PlatformData(2850, 550, 150, 40),
        PlatformData(3050, 550, 300, 40),
      ],
      collectibles: [
        CollectibleData(150, 520),
        CollectibleData(430, 470),
        CollectibleData(640, 420),
        CollectibleData(860, 470),
        CollectibleData(1150, 520),
        CollectibleData(1400, 450),
        CollectibleData(1580, 390),
        CollectibleData(1750, 450),
        CollectibleData(2000, 520),
        CollectibleData(2300, 470),
        CollectibleData(2500, 420),
        CollectibleData(2700, 470, type: CollectibleType.dreamPiece),
        CollectibleData(3150, 520),
      ],
    );
  }

  // ========== Level 3: ضفة النهر (River Bank) ==========
  static LevelInfo _level3() {
    return LevelInfo(
      theme: 'river_bank',
      width: 3500,
      height: 800,
      startX: 80,
      startY: 500,
      goalX: 3300,
      goalY: 400,
      platforms: [
        PlatformData(0, 550, 250, 40),
        PlatformData(400, 550, 150, 40),
        PlatformData(700, 500, 150, 30),
        PlatformData(1000, 550, 200, 40),
        PlatformData(1350, 550, 150, 40),
        PlatformData(1700, 500, 200, 30),
        PlatformData(2050, 550, 200, 40),
        PlatformData(2400, 450, 150, 30),
        PlatformData(2700, 550, 200, 40),
        PlatformData(3050, 450, 300, 40),
      ],
      movingPlatforms: [
        MovingPlatformData(300, 480, 100, 25, 120, 60),
        MovingPlatformData(900, 450, 100, 25, 100, 70),
        MovingPlatformData(1550, 480, 100, 25, 150, 50),
        MovingPlatformData(1950, 400, 100, 25, 100, 80, isVertical: true),
        MovingPlatformData(2600, 500, 100, 25, 100, 60),
      ],
      collectibles: [
        CollectibleData(150, 520),
        CollectibleData(350, 450),
        CollectibleData(470, 520),
        CollectibleData(770, 470),
        CollectibleData(950, 420),
        CollectibleData(1100, 520),
        CollectibleData(1600, 450),
        CollectibleData(1800, 470),
        CollectibleData(2000, 370),
        CollectibleData(2150, 520),
        CollectibleData(2450, 420),
        CollectibleData(2650, 470, type: CollectibleType.dreamPiece),
        CollectibleData(3150, 420),
      ],
    );
  }

  // ========== Level 4: جبال الغروب (Sunset Mountains) ==========
  static LevelInfo _level4() {
    return LevelInfo(
      theme: 'sunset_mountains',
      width: 3500,
      height: 800,
      startX: 80,
      startY: 500,
      goalX: 3300,
      goalY: 400,
      platforms: [
        PlatformData(0, 550, 250, 40),
        PlatformData(350, 500, 150, 30),
        PlatformData(600, 450, 200, 30),
        PlatformData(900, 400, 150, 30),
        PlatformData(1100, 500, 200, 40),
        PlatformData(1400, 550, 250, 40),
        PlatformData(1750, 500, 150, 30),
        PlatformData(1980, 450, 200, 30),
        PlatformData(2280, 500, 200, 40),
        PlatformData(2550, 550, 200, 40),
        PlatformData(2800, 500, 150, 30),
        PlatformData(3050, 450, 300, 40),
      ],
      enemies: [
        EnemyData(700, 450, 150, 50),
        EnemyData(1500, 550, 200, 40),
        EnemyData(2350, 500, 150, 55),
      ],
      collectibles: [
        CollectibleData(150, 520),
        CollectibleData(420, 470),
        CollectibleData(700, 420),
        CollectibleData(970, 370),
        CollectibleData(1200, 470),
        CollectibleData(1550, 520),
        CollectibleData(1820, 470),
        CollectibleData(2080, 420),
        CollectibleData(2380, 470),
        CollectibleData(2650, 520),
        CollectibleData(2880, 470, type: CollectibleType.dreamPiece),
        CollectibleData(3150, 420),
      ],
    );
  }

  // ========== Level 5: كهوف الكريستال (Crystal Caves) ==========
  static LevelInfo _level5() {
    return LevelInfo(
      theme: 'crystal_caves',
      width: 3500,
      height: 800,
      startX: 80,
      startY: 500,
      goalX: 3300,
      goalY: 350,
      platforms: [
        PlatformData(0, 550, 200, 40, type: PlatformType.crystal),
        PlatformData(280, 500, 120, 25, type: PlatformType.crystal),
        PlatformData(480, 450, 120, 25, type: PlatformType.crystal),
        PlatformData(680, 400, 120, 25, type: PlatformType.crystal),
        PlatformData(850, 500, 200, 40, type: PlatformType.crystal),
        PlatformData(1150, 450, 120, 25, type: PlatformType.crystal),
        PlatformData(1350, 500, 150, 30, type: PlatformType.crystal),
        PlatformData(1600, 550, 200, 40, type: PlatformType.crystal),
        PlatformData(1900, 480, 120, 25, type: PlatformType.crystal),
        PlatformData(2100, 420, 120, 25, type: PlatformType.crystal),
        PlatformData(2300, 500, 200, 40, type: PlatformType.crystal),
        PlatformData(2600, 450, 150, 30, type: PlatformType.crystal),
        PlatformData(2850, 400, 120, 25, type: PlatformType.crystal),
        PlatformData(3050, 400, 300, 40, type: PlatformType.crystal),
      ],
      enemies: [
        EnemyData(950, 500, 150, 50),
        EnemyData(1700, 550, 150, 60),
        EnemyData(2400, 500, 150, 55),
      ],
      collectibles: [
        CollectibleData(100, 520),
        CollectibleData(340, 470),
        CollectibleData(540, 420),
        CollectibleData(740, 370),
        CollectibleData(950, 470),
        CollectibleData(1210, 420),
        CollectibleData(1420, 470),
        CollectibleData(1700, 520),
        CollectibleData(1960, 450),
        CollectibleData(2160, 390),
        CollectibleData(2400, 470),
        CollectibleData(2670, 420),
        CollectibleData(2920, 370, type: CollectibleType.dreamPiece),
        CollectibleData(3150, 370),
      ],
    );
  }

  // ========== Level 6: واحة الصحراء (Desert Oasis) ==========
  static LevelInfo _level6() {
    return LevelInfo(
      theme: 'desert_oasis',
      width: 4000,
      height: 800,
      startX: 80,
      startY: 500,
      goalX: 3800,
      goalY: 450,
      platforms: [
        PlatformData(0, 550, 250, 40, type: PlatformType.sand),
        PlatformData(350, 550, 200, 40, type: PlatformType.sand),
        PlatformData(650, 500, 150, 30, type: PlatformType.sand),
        PlatformData(900, 550, 200, 40, type: PlatformType.sand),
        PlatformData(1200, 500, 120, 30, type: PlatformType.sand),
        PlatformData(1450, 450, 150, 30, type: PlatformType.sand),
        PlatformData(1700, 550, 250, 40, type: PlatformType.sand),
        PlatformData(2050, 500, 150, 30, type: PlatformType.sand),
        PlatformData(2300, 450, 150, 30, type: PlatformType.sand),
        PlatformData(2550, 550, 200, 40, type: PlatformType.sand),
        PlatformData(2850, 500, 150, 30, type: PlatformType.sand),
        PlatformData(3100, 450, 150, 30, type: PlatformType.sand),
        PlatformData(3350, 550, 200, 40, type: PlatformType.sand),
        PlatformData(3600, 500, 300, 40, type: PlatformType.sand),
      ],
      movingPlatforms: [
        MovingPlatformData(550, 480, 100, 25, 100, 50),
        MovingPlatformData(1950, 450, 100, 25, 100, 60),
        MovingPlatformData(2750, 450, 100, 25, 80, 70),
      ],
      enemies: [
        EnemyData(450, 550, 150, 45),
        EnemyData(1000, 550, 150, 50),
        EnemyData(1800, 550, 200, 55),
        EnemyData(2650, 550, 150, 50),
        EnemyData(3450, 550, 150, 60),
      ],
      collectibles: [
        CollectibleData(150, 520),
        CollectibleData(450, 520),
        CollectibleData(720, 470),
        CollectibleData(1000, 520),
        CollectibleData(1270, 470),
        CollectibleData(1520, 420),
        CollectibleData(1800, 520),
        CollectibleData(2120, 470),
        CollectibleData(2370, 420),
        CollectibleData(2650, 520),
        CollectibleData(2920, 470),
        CollectibleData(3170, 420, type: CollectibleType.dreamPiece),
        CollectibleData(3450, 520),
        CollectibleData(3700, 470),
      ],
    );
  }

  // ========== Level 7: الجسر المعلق (Hanging Bridge) ==========
  static LevelInfo _level7() {
    return LevelInfo(
      theme: 'hanging_bridge',
      width: 4000,
      height: 900,
      startX: 80,
      startY: 500,
      goalX: 3800,
      goalY: 400,
      platforms: [
        PlatformData(0, 550, 200, 40, type: PlatformType.wood),
        PlatformData(300, 500, 100, 25, type: PlatformType.wood),
        PlatformData(500, 450, 80, 25, type: PlatformType.wood),
        PlatformData(680, 500, 80, 25, type: PlatformType.wood),
        PlatformData(850, 550, 150, 40, type: PlatformType.wood),
        PlatformData(1100, 480, 80, 25, type: PlatformType.wood),
        PlatformData(1280, 420, 80, 25, type: PlatformType.wood),
        PlatformData(1450, 480, 100, 25, type: PlatformType.wood),
        PlatformData(1650, 550, 200, 40, type: PlatformType.wood),
        PlatformData(1950, 500, 80, 25, type: PlatformType.wood),
        PlatformData(2130, 440, 80, 25, type: PlatformType.wood),
        PlatformData(2300, 380, 80, 25, type: PlatformType.wood),
        PlatformData(2480, 440, 100, 25, type: PlatformType.wood),
        PlatformData(2680, 500, 150, 40, type: PlatformType.wood),
        PlatformData(2950, 450, 100, 25, type: PlatformType.wood),
        PlatformData(3150, 500, 150, 40, type: PlatformType.wood),
        PlatformData(3400, 450, 100, 25, type: PlatformType.wood),
        PlatformData(3600, 450, 300, 40, type: PlatformType.wood),
      ],
      movingPlatforms: [
        MovingPlatformData(200, 470, 80, 20, 80, 50),
        MovingPlatformData(1000, 500, 80, 20, 100, 60),
        MovingPlatformData(1850, 470, 80, 20, 80, 70),
        MovingPlatformData(2850, 420, 80, 20, 80, 65),
      ],
      enemies: [
        EnemyData(900, 550, 120, 55),
        EnemyData(1750, 550, 150, 50),
        EnemyData(2750, 500, 120, 60),
        EnemyData(3200, 500, 120, 55),
      ],
      collectibles: [
        CollectibleData(100, 520),
        CollectibleData(350, 470),
        CollectibleData(540, 420),
        CollectibleData(730, 470),
        CollectibleData(930, 520),
        CollectibleData(1150, 450),
        CollectibleData(1330, 390),
        CollectibleData(1510, 450),
        CollectibleData(1750, 520),
        CollectibleData(2000, 470),
        CollectibleData(2180, 410),
        CollectibleData(2350, 350),
        CollectibleData(2530, 410),
        CollectibleData(2760, 470),
        CollectibleData(3480, 420, type: CollectibleType.dreamPiece),
        CollectibleData(3700, 420),
      ],
    );
  }

  // ========== Level 8: قمة الثلج (Snow Peak) ==========
  static LevelInfo _level8() {
    return LevelInfo(
      theme: 'snow_peak',
      width: 4000,
      height: 900,
      startX: 80,
      startY: 500,
      goalX: 3800,
      goalY: 350,
      platforms: [
        PlatformData(0, 550, 200, 40, type: PlatformType.ice),
        PlatformData(300, 500, 150, 30, type: PlatformType.ice),
        PlatformData(550, 450, 120, 25, type: PlatformType.ice),
        PlatformData(780, 400, 120, 25, type: PlatformType.ice),
        PlatformData(1000, 500, 200, 40, type: PlatformType.ice),
        PlatformData(1300, 450, 120, 25, type: PlatformType.ice),
        PlatformData(1500, 400, 120, 25, type: PlatformType.ice),
        PlatformData(1700, 500, 200, 40, type: PlatformType.ice),
        PlatformData(2000, 450, 120, 25, type: PlatformType.ice),
        PlatformData(2200, 400, 100, 25, type: PlatformType.ice),
        PlatformData(2400, 350, 120, 25, type: PlatformType.ice),
        PlatformData(2600, 450, 150, 30, type: PlatformType.ice),
        PlatformData(2850, 500, 200, 40, type: PlatformType.ice),
        PlatformData(3150, 450, 120, 25, type: PlatformType.ice),
        PlatformData(3350, 400, 120, 25, type: PlatformType.ice),
        PlatformData(3600, 400, 300, 40, type: PlatformType.ice),
      ],
      movingPlatforms: [
        MovingPlatformData(200, 470, 100, 25, 100, 55),
        MovingPlatformData(1200, 420, 100, 25, 80, 60),
        MovingPlatformData(1900, 420, 100, 25, 100, 65),
        MovingPlatformData(3050, 400, 80, 20, 80, 70),
      ],
      enemies: [
        EnemyData(1100, 500, 150, 55),
        EnemyData(1800, 500, 150, 60),
        EnemyData(2700, 450, 120, 55),
        EnemyData(2950, 500, 150, 60),
        EnemyData(3500, 400, 80, 50),
      ],
      collectibles: [
        CollectibleData(100, 520),
        CollectibleData(370, 470),
        CollectibleData(620, 420),
        CollectibleData(850, 370),
        CollectibleData(1100, 470),
        CollectibleData(1370, 420),
        CollectibleData(1570, 370),
        CollectibleData(1800, 470),
        CollectibleData(2070, 420),
        CollectibleData(2270, 370),
        CollectibleData(2470, 320),
        CollectibleData(2700, 420),
        CollectibleData(2950, 470),
        CollectibleData(3220, 420),
        CollectibleData(3420, 370, type: CollectibleType.dreamPiece),
        CollectibleData(3700, 370),
      ],
    );
  }

  // ========== Level 9: برج السحاب (Cloud Tower) ==========
  // Vertical challenge
  static LevelInfo _level9() {
    return LevelInfo(
      theme: 'cloud_tower',
      width: 1500,
      height: 3000,
      startX: 200,
      startY: 2800,
      goalX: 700,
      goalY: 200,
      platforms: [
        // Bottom
        PlatformData(0, 2850, 500, 40, type: PlatformType.cloud),
        PlatformData(100, 2700, 120, 25, type: PlatformType.cloud),
        PlatformData(350, 2600, 120, 25, type: PlatformType.cloud),
        PlatformData(150, 2480, 120, 25, type: PlatformType.cloud),
        PlatformData(400, 2360, 120, 25, type: PlatformType.cloud),
        PlatformData(100, 2240, 150, 30, type: PlatformType.cloud),
        PlatformData(350, 2120, 120, 25, type: PlatformType.cloud),
        PlatformData(150, 2000, 120, 25, type: PlatformType.cloud),
        PlatformData(380, 1880, 120, 25, type: PlatformType.cloud),
        PlatformData(130, 1760, 150, 30, type: PlatformType.cloud),
        PlatformData(350, 1640, 120, 25, type: PlatformType.cloud),
        PlatformData(100, 1520, 120, 25, type: PlatformType.cloud),
        PlatformData(330, 1400, 120, 25, type: PlatformType.cloud),
        PlatformData(150, 1280, 150, 30, type: PlatformType.cloud),
        PlatformData(370, 1160, 120, 25, type: PlatformType.cloud),
        PlatformData(120, 1040, 120, 25, type: PlatformType.cloud),
        PlatformData(350, 920, 120, 25, type: PlatformType.cloud),
        PlatformData(100, 800, 150, 30, type: PlatformType.cloud),
        PlatformData(350, 680, 120, 25, type: PlatformType.cloud),
        PlatformData(150, 560, 120, 25, type: PlatformType.cloud),
        PlatformData(350, 440, 120, 25, type: PlatformType.cloud),
        PlatformData(130, 320, 150, 30, type: PlatformType.cloud),
        PlatformData(500, 250, 400, 40, type: PlatformType.cloud),
      ],
      movingPlatforms: [
        MovingPlatformData(250, 2550, 80, 20, 120, 50),
        MovingPlatformData(280, 1950, 80, 20, 100, 60),
        MovingPlatformData(250, 1350, 80, 20, 120, 65),
        MovingPlatformData(270, 750, 80, 20, 100, 70),
      ],
      enemies: [
        EnemyData(200, 2240, 100, 40),
        EnemyData(200, 1760, 100, 45),
        EnemyData(200, 1280, 100, 50),
        EnemyData(200, 800, 100, 55),
      ],
      collectibles: [
        CollectibleData(160, 2670),
        CollectibleData(410, 2570),
        CollectibleData(210, 2450),
        CollectibleData(460, 2330),
        CollectibleData(170, 2210),
        CollectibleData(410, 2090),
        CollectibleData(210, 1970),
        CollectibleData(440, 1850),
        CollectibleData(190, 1730),
        CollectibleData(410, 1610),
        CollectibleData(160, 1490),
        CollectibleData(390, 1370),
        CollectibleData(210, 1250),
        CollectibleData(430, 1130),
        CollectibleData(180, 1010),
        CollectibleData(410, 890),
        CollectibleData(160, 770),
        CollectibleData(410, 650),
        CollectibleData(210, 530),
        CollectibleData(410, 410, type: CollectibleType.dreamPiece),
        CollectibleData(700, 220),
      ],
    );
  }

  // ========== Level 10: معبد الجوهرة (Jewel Temple) ==========
  // Final level - all challenges combined
  static LevelInfo _level10() {
    return LevelInfo(
      theme: 'jewel_temple',
      width: 5000,
      height: 900,
      startX: 80,
      startY: 500,
      goalX: 4800,
      goalY: 350,
      platforms: [
        PlatformData(0, 550, 200, 40),
        PlatformData(300, 500, 120, 25),
        PlatformData(520, 450, 100, 25),
        PlatformData(720, 400, 100, 25),
        PlatformData(920, 500, 200, 40),
        PlatformData(1200, 450, 100, 25),
        PlatformData(1400, 400, 100, 25),
        PlatformData(1600, 350, 100, 25),
        PlatformData(1800, 450, 150, 30),
        PlatformData(2050, 550, 200, 40),
        PlatformData(2350, 500, 120, 25),
        PlatformData(2550, 450, 100, 25),
        PlatformData(2750, 400, 100, 25),
        PlatformData(2950, 500, 200, 40),
        PlatformData(3250, 450, 120, 25),
        PlatformData(3450, 400, 100, 25),
        PlatformData(3650, 350, 100, 25),
        PlatformData(3850, 450, 200, 40),
        PlatformData(4100, 400, 120, 25),
        PlatformData(4300, 350, 100, 25),
        PlatformData(4500, 400, 400, 40),
      ],
      movingPlatforms: [
        MovingPlatformData(200, 470, 80, 20, 80, 55),
        MovingPlatformData(1100, 420, 80, 20, 80, 60),
        MovingPlatformData(1950, 420, 80, 20, 100, 65),
        MovingPlatformData(2250, 470, 80, 20, 80, 70),
        MovingPlatformData(3150, 420, 80, 20, 80, 65),
        MovingPlatformData(4000, 370, 80, 20, 80, 75),
      ],
      enemies: [
        EnemyData(1000, 500, 150, 55),
        EnemyData(1900, 450, 120, 60),
        EnemyData(2150, 550, 150, 50),
        EnemyData(3050, 500, 150, 60),
        EnemyData(3950, 450, 150, 55),
        EnemyData(4600, 400, 100, 65),
      ],
      collectibles: [
        CollectibleData(100, 520),
        CollectibleData(370, 470),
        CollectibleData(580, 420),
        CollectibleData(790, 370),
        CollectibleData(1020, 470),
        CollectibleData(1270, 420),
        CollectibleData(1470, 370),
        CollectibleData(1670, 320),
        CollectibleData(1880, 420),
        CollectibleData(2150, 520),
        CollectibleData(2420, 470),
        CollectibleData(2620, 420),
        CollectibleData(2820, 370),
        CollectibleData(3050, 470),
        CollectibleData(3320, 420),
        CollectibleData(3520, 370),
        CollectibleData(3720, 320),
        CollectibleData(3950, 420),
        CollectibleData(4170, 370),
        CollectibleData(4370, 320, type: CollectibleType.dreamPiece),
        CollectibleData(4700, 370),
      ],
    );
  }
}
