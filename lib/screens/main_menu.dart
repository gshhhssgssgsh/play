import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'level_select.dart';
import 'settings_screen.dart';

class MainMenu extends StatefulWidget {
  const MainMenu({super.key});

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> with TickerProviderStateMixin {
  late AnimationController _bgController;
  late AnimationController _menuController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();
    _menuController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _bgController.dispose();
    _menuController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _bgController,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(
                    const Color(0xFF1a237e),
                    const Color(0xFF0d47a1),
                    (_bgController.value * 2).clamp(0.0, 1.0),
                  )!,
                  Color.lerp(
                    const Color(0xFF4a148c),
                    const Color(0xFF311b92),
                    ((_bgController.value - 0.5).abs() * 2).clamp(0.0, 1.0),
                  )!,
                  Color.lerp(
                    const Color(0xFF1b5e20),
                    const Color(0xFF004d40),
                    (_bgController.value),
                  )!,
                ],
              ),
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  ..._buildStars(),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildAnimatedWidget(0.0, 0.3, _buildTitle()),
                        const SizedBox(height: 15),
                        _buildAnimatedWidget(0.1, 0.4, _buildSubtitle()),
                        const SizedBox(height: 60),
                        _buildAnimatedWidget(0.3, 0.6, _buildMenuButton(
                          'اللعب',
                          Icons.play_arrow_rounded,
                          const Color(0xFFFFD700),
                          () => _startGame(context),
                        )),
                        const SizedBox(height: 16),
                        _buildAnimatedWidget(0.4, 0.7, _buildMenuButton(
                          'اختيار المرحلة',
                          Icons.grid_view_rounded,
                          const Color(0xFF64FFDA),
                          () => _selectLevel(context),
                        )),
                        const SizedBox(height: 16),
                        _buildAnimatedWidget(0.5, 0.8, _buildMenuButton(
                          'الإعدادات',
                          Icons.settings_rounded,
                          const Color(0xFFFF9800),
                          () => _openSettings(context),
                        )),
                        const SizedBox(height: 16),
                        _buildAnimatedWidget(0.6, 0.9, _buildMenuButton(
                          'خروج',
                          Icons.exit_to_app_rounded,
                          const Color(0xFFE53935),
                          () => _exitGame(),
                        )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildStars() {
    final stars = <Widget>[];
    final positions = [
      [0.1, 0.1], [0.3, 0.05], [0.5, 0.15], [0.7, 0.08], [0.9, 0.12],
      [0.15, 0.25], [0.85, 0.3], [0.2, 0.85], [0.8, 0.9], [0.5, 0.92],
      [0.05, 0.5], [0.95, 0.6], [0.4, 0.35], [0.6, 0.4],
    ];
    for (var i = 0; i < positions.length; i++) {
      final phase = i * 0.3;
      final opacity = (0.3 + 0.7 * (((_bgController.value + phase) % 1.0 - 0.5).abs() * 2)).clamp(0.0, 1.0);
      stars.add(Positioned(
        left: MediaQuery.of(context).size.width * positions[i][0],
        top: MediaQuery.of(context).size.height * positions[i][1],
        child: Opacity(
          opacity: opacity,
          child: Text(
            i % 3 == 0 ? '✦' : (i % 3 == 1 ? '✧' : '⋆'),
            style: TextStyle(
              color: Color.fromRGBO(255, 255, 255, 0.8),
              fontSize: 8 + (i % 4) * 4.0,
            ),
          ),
        ),
      ));
    }
    return stars;
  }

  Widget _buildAnimatedWidget(double start, double end, Widget child) {
    final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _menuController,
        curve: Interval(start, end, curve: Curves.easeOutBack),
      ),
    );
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return Opacity(
          opacity: animation.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - animation.value)),
            child: child,
          ),
        );
      },
    );
  }

  Widget _buildTitle() {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [Color(0xFFFFD700), Color(0xFFFFA726), Color(0xFFFFD700)],
      ).createShader(bounds),
      child: const Text(
        '✦ جوهرة الأحلام ✦',
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: [
            Shadow(color: Color(0xFFFFD700), blurRadius: 30),
            Shadow(color: Color(0xFFFF8F00), blurRadius: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    return Text(
      'مغامرة عادل للبحث عن الجوهرة السحرية',
      textDirection: TextDirection.rtl,
      style: TextStyle(
        fontSize: 16,
        color: Color.fromRGBO(255, 255, 255, 0.8),
        fontWeight: FontWeight.w300,
      ),
    );
  }

  Widget _buildMenuButton(String text, IconData icon, Color color, VoidCallback onTap) {
    return SizedBox(
      width: 280,
      height: 56,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Color.fromRGBO(color.red, color.green, color.blue, 0.15),
          foregroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: BorderSide(color: Color.fromRGBO(color.red, color.green, color.blue, 0.5), width: 1.5),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28),
            const SizedBox(width: 12),
            Text(
              text,
              textDirection: TextDirection.rtl,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  void _startGame(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const LevelSelectScreen()),
    );
  }

  void _selectLevel(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const LevelSelectScreen()),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
  }

  void _exitGame() {
    SystemNavigator.pop();
  }
}
