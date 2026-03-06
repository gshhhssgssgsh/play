import 'package:flutter/material.dart';
import '../data/game_data.dart';
import 'story_screen.dart';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen>
    with SingleTickerProviderStateMixin {
  int _unlockedLevel = 1;
  Map<int, int> _levelGems = {};
  late AnimationController _controller;

  static const List<Map<String, dynamic>> levelInfo = [
    {'name': 'الحقول الخضراء', 'icon': '🌿', 'color': Color(0xFF4CAF50)},
    {'name': 'الغابة المسحورة', 'icon': '🌳', 'color': Color(0xFF2E7D32)},
    {'name': 'ضفة النهر', 'icon': '🏞️', 'color': Color(0xFF0288D1)},
    {'name': 'جبال الغروب', 'icon': '🏔️', 'color': Color(0xFFE65100)},
    {'name': 'كهوف الكريستال', 'icon': '💎', 'color': Color(0xFF7B1FA2)},
    {'name': 'واحة الصحراء', 'icon': '🏜️', 'color': Color(0xFFF9A825)},
    {'name': 'الجسر المعلق', 'icon': '🌉', 'color': Color(0xFF795548)},
    {'name': 'قمة الثلج', 'icon': '❄️', 'color': Color(0xFF4FC3F7)},
    {'name': 'برج السحاب', 'icon': '☁️', 'color': Color(0xFF90A4AE)},
    {'name': 'معبد الجوهرة', 'icon': '💫', 'color': Color(0xFFFFD700)},
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..forward();
    _loadData();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final level = await GameData.getUnlockedLevel();
    final Map<int, int> gems = {};
    for (int i = 1; i <= 10; i++) {
      gems[i] = await GameData.getGemsCollected(i);
    }
    if (mounted) {
      setState(() {
        _unlockedLevel = level;
        _levelGems = gems;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1a237e), Color(0xFF0d1b2a)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    ),
                    const Expanded(
                      child: Text(
                        'اختيار المرحلة',
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.2,
                    ),
                    itemCount: 10,
                    itemBuilder: (context, index) {
                      final level = index + 1;
                      final isUnlocked = level <= _unlockedLevel;
                      final info = levelInfo[index];
                      final delay = index * 0.08;

                      final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
                        CurvedAnimation(
                          parent: _controller,
                          curve: Interval(
                            delay.clamp(0.0, 0.8),
                            (delay + 0.3).clamp(0.0, 1.0),
                            curve: Curves.easeOutBack,
                          ),
                        ),
                      );

                      return AnimatedBuilder(
                        animation: animation,
                        builder: (context, _) {
                          return Opacity(
                            opacity: animation.value.clamp(0.0, 1.0),
                            child: Transform.scale(
                              scale: 0.5 + (animation.value * 0.5),
                              child: _buildLevelCard(level, isUnlocked, info),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLevelCard(int level, bool isUnlocked, Map<String, dynamic> info) {
    final color = info['color'] as Color;
    final gems = _levelGems[level] ?? 0;
    final isPerfect = gems >= 5;

    return GestureDetector(
      onTap: isUnlocked ? () => _playLevel(level) : null,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: isUnlocked
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.fromRGBO(color.red, color.green, color.blue, 0.6),
                    Color.fromRGBO(color.red, color.green, color.blue, 0.3),
                  ],
                )
              : const LinearGradient(
                  colors: [
                    Color.fromRGBO(66, 66, 66, 0.5),
                    Color.fromRGBO(33, 33, 33, 0.5),
                  ],
                ),
          border: Border.all(
            color: isUnlocked
                ? Color.fromRGBO(color.red, color.green, color.blue, 0.7)
                : const Color(0xFF616161),
            width: 2,
          ),
          boxShadow: isUnlocked
              ? [BoxShadow(color: Color.fromRGBO(color.red, color.green, color.blue, 0.3), blurRadius: 12, spreadRadius: 1)]
              : null,
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isUnlocked ? (info['icon'] as String) : '🔒',
                    style: const TextStyle(fontSize: 32),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$level',
                    style: TextStyle(
                      color: isUnlocked ? Colors.white : const Color(0xFF757575),
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    info['name'] as String,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      color: isUnlocked ? Colors.white70 : const Color(0xFF616161),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (isUnlocked && isPerfect)
              const Positioned(
                top: 8,
                right: 8,
                child: Icon(Icons.star_rounded, color: Colors.amber, size: 28),
              ),
            if (isUnlocked && !isPerfect)
              Positioned(
                top: 10,
                right: 10,
                child: Text(
                  '💎 $gems/5',
                  style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _playLevel(int level) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => StoryScreen(level: level),
      ),
    );
  }
}
