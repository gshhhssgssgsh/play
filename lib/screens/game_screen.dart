import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flame/game.dart';
import '../game/dream_jewel_game.dart';
import '../data/game_data.dart';
import 'level_select.dart';
import 'story_screen.dart';

class GameScreen extends StatefulWidget {
  final int level;
  const GameScreen({super.key, required this.level});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late DreamJewelGame _game;
  bool _isPaused = false;
  bool _levelComplete = false;
  bool _gameOver = false;
  late AnimationController _hudAnimController;
  late AnimationController _overlayAnimController;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    
    _hudAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();

    _overlayAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _game = DreamJewelGame(
      level: widget.level,
      onLevelComplete: _onLevelComplete,
      onGameOver: _onGameOver,
    );
  }

  @override
  void dispose() {
    _hudAnimController.dispose();
    _overlayAnimController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  void _onLevelComplete() async {
    await GameData.unlockLevel(widget.level + 1);
    await GameData.saveGemsCollected(widget.level, _game.gems);
    await GameData.saveTime(widget.level, _game.timeElapsed);
    await GameData.saveDeaths(widget.level, _game.deaths);
    await GameData.addScore(_game.score);
    _overlayAnimController.forward(from: 0);
    setState(() => _levelComplete = true);
  }

  void _onGameOver() {
    _overlayAnimController.forward(from: 0);
    setState(() => _gameOver = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Game
          GameWidget(game: _game),
          
          // HUD - Top bar with slide-in animation
          SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, -1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: _hudAnimController,
              curve: Curves.easeOutCubic,
            )),
            child: Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Pause button
                      _hudButton(Icons.pause_rounded, () => setState(() {
                        _isPaused = true;
                        _game.pauseEngine();
                      })),
                      // Level info with gradient bg
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withOpacity(0.5),
                              Colors.black.withOpacity(0.3),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: const Color(0xFFFFD700).withOpacity(0.3),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          'المرحلة ${widget.level}',
                          style: const TextStyle(
                            color: Color(0xFFFFD700),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      // Stats row
                      Row(
                        children: [
                          _animatedInfoChip('💎', () => '${_game.gems}/${_game.totalGems}', const Color(0xFF64FFDA)),
                          const SizedBox(width: 8),
                          _animatedInfoChip('⏱️', () => _formatTime(_game.timeElapsed), const Color(0xFFFFAB40)),
                          const SizedBox(width: 8),
                          _animatedInfoChip('💀', () => _game.deaths.toString(), const Color(0xFFEF5350)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // On-screen controls - Left Side (D-pad style)
          Positioned(
            bottom: 25,
            left: 25,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Left button
                _buildDirectionButton(
                  icon: Icons.arrow_back_ios_rounded,
                  onPress: () => _game.moveLeft = true,
                  onRelease: () => _game.moveLeft = false,
                  size: 68,
                ),
                const SizedBox(width: 12),
                // Right button
                _buildDirectionButton(
                  icon: Icons.arrow_forward_ios_rounded,
                  onPress: () => _game.moveRight = true,
                  onRelease: () => _game.moveRight = false,
                  size: 68,
                ),
              ],
            ),
          ),

          // Action controls - Right Side
          Positioned(
            bottom: 25,
            right: 25,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Slide Button
                _buildActionButton(
                  icon: Icons.fast_forward_rounded,
                  label: 'انزلاق',
                  color: const Color(0xFF64FFDA),
                  onTap: () => _game.slidePressed = true,
                  size: 62,
                ),
                const SizedBox(width: 15),
                // Jump Button (larger)
                _buildActionButton(
                  icon: Icons.keyboard_arrow_up_rounded,
                  label: 'قفز',
                  color: const Color(0xFFFFD700),
                  onTap: () => _game.jumpPressed = true,
                  size: 82,
                  isPrimary: true,
                ),
              ],
            ),
          ),

          // Pause overlay
          if (_isPaused) _buildPauseOverlay(),

          // Level complete overlay
          if (_levelComplete) _buildLevelCompleteOverlay(),

          // Game over overlay
          if (_gameOver) _buildGameOverOverlay(),
        ],
      ),
    );
  }

  String _formatTime(double seconds) {
    final mins = (seconds / 60).floor();
    final secs = (seconds % 60).floor();
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Widget _hudButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withOpacity(0.4),
          border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _animatedInfoChip(String emoji, String Function() value, Color accentColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.45),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accentColor.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.1),
            blurRadius: 6,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 5),
          Text(
            value(),
            style: TextStyle(
              color: accentColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDirectionButton({
    required IconData icon,
    required VoidCallback onPress,
    required VoidCallback onRelease,
    double size = 68,
  }) {
    return GestureDetector(
      onTapDown: (_) => onPress(),
      onTapUp: (_) => onRelease(),
      onTapCancel: () => onRelease(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              Colors.white.withOpacity(0.12),
              Colors.white.withOpacity(0.05),
            ],
          ),
          border: Border.all(
            color: Colors.white.withOpacity(0.35),
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: Colors.white.withOpacity(0.05),
              blurRadius: 2,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white.withOpacity(0.9), size: 30),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    double size = 68,
    bool isPrimary = false,
  }) {
    return GestureDetector(
      onTapDown: (_) => onTap(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withOpacity(isPrimary ? 0.35 : 0.25),
              color.withOpacity(isPrimary ? 0.15 : 0.08),
            ],
          ),
          border: Border.all(
            color: color.withOpacity(0.65),
            width: isPrimary ? 3.5 : 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: isPrimary ? 18 : 12,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: isPrimary ? 36 : 28),
            if (!isPrimary)
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPauseOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.75),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Pause icon
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFFD700).withOpacity(0.15),
                border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.5), width: 2),
              ),
              child: const Icon(Icons.pause_rounded, color: Color(0xFFFFD700), size: 40),
            ),
            const SizedBox(height: 20),
            const Text(
              'إيقاف مؤقت',
              textDirection: TextDirection.rtl,
              style: TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'المرحلة ${widget.level}',
              style: TextStyle(color: Colors.white60, fontSize: 16),
            ),
            const SizedBox(height: 35),
            _overlayButton('متابعة', const Color(0xFF4CAF50), Icons.play_arrow_rounded, () {
              setState(() => _isPaused = false);
              _game.resumeEngine();
            }),
            const SizedBox(height: 12),
            _overlayButton('إعادة المحاولة', const Color(0xFFFF9800), Icons.replay_rounded, () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => GameScreen(level: widget.level)),
              );
            }),
            const SizedBox(height: 12),
            _overlayButton('القائمة الرئيسية', const Color(0xFFE53935), Icons.home_rounded, () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LevelSelectScreen()),
                (route) => route.isFirst,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelCompleteOverlay() {
    final isLastLevel = widget.level >= 10;
    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 60)),
            const SizedBox(height: 12),
            Text(
              isLastLevel ? 'مبروك! وجدت جوهرة الأحلام!' : 'أحسنت! اكتملت المرحلة!',
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 16),
            // Stats cards
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(horizontal: 40),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _statCard('💎', '${_game.gems}/${_game.totalGems}', 'جواهر'),
                  Container(width: 1, height: 40, color: Colors.white12, margin: const EdgeInsets.symmetric(horizontal: 16)),
                  _statCard('⏱️', _formatTime(_game.timeElapsed), 'الوقت'),
                  Container(width: 1, height: 40, color: Colors.white12, margin: const EdgeInsets.symmetric(horizontal: 16)),
                  _statCard('💀', '${_game.deaths}', 'وفيات'),
                  Container(width: 1, height: 40, color: Colors.white12, margin: const EdgeInsets.symmetric(horizontal: 16)),
                  _statCard('⭐', '${_game.score}', 'نقاط'),
                ],
              ),
            ),
            if (isLastLevel) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  'عادل حقق حلمه ووجد الجوهرة السحرية!\n'
                  'السعادة الحقيقية ليست في الجوهرة...\n'
                  'بل في الرحلة والأحباب الذين نحملهم في قلوبنا ❤️',
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 25),
            if (!isLastLevel)
              _overlayButton('المرحلة التالية', const Color(0xFF4CAF50), Icons.arrow_forward_rounded, () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => StoryScreen(level: widget.level + 1),
                  ),
                );
              }),
            const SizedBox(height: 10),
            _overlayButton('إعادة اللعب', const Color(0xFFFF9800), Icons.replay_rounded, () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => GameScreen(level: widget.level)),
              );
            }),
            const SizedBox(height: 10),
            _overlayButton('القائمة الرئيسية', const Color(0xFF78909C), Icons.home_rounded, () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LevelSelectScreen()),
                (route) => route.isFirst,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String emoji, String value, String label) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textDirection: TextDirection.rtl,
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildGameOverOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.85),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('😢', style: TextStyle(fontSize: 60)),
            const SizedBox(height: 16),
            const Text(
              'انتهت المحاولات!',
              textDirection: TextDirection.rtl,
              style: TextStyle(
                color: Color(0xFFE53935),
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'لا تستسلم يا عادل! حاول مرة أخرى',
              textDirection: TextDirection.rtl,
              style: TextStyle(color: Colors.white60, fontSize: 18),
            ),
            const SizedBox(height: 30),
            _overlayButton('إعادة المحاولة', const Color(0xFF4CAF50), Icons.replay_rounded, () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => GameScreen(level: widget.level)),
              );
            }),
            const SizedBox(height: 12),
            _overlayButton('اختيار مرحلة', const Color(0xFFFF9800), Icons.view_list_rounded, () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LevelSelectScreen()),
                (route) => route.isFirst,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _overlayButton(String text, Color color, IconData icon, VoidCallback onTap) {
    return SizedBox(
      width: 240,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 22),
        label: Text(
          text,
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withOpacity(0.2),
          foregroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
            side: BorderSide(color: color.withOpacity(0.5), width: 1.5),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}
