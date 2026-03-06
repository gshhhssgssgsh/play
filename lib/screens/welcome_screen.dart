import 'package:flutter/material.dart';
import '../data/game_data.dart';
import 'main_menu.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;
  late Animation<double> _buttonFadeIn;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );
    _fadeIn = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5, curve: Curves.easeIn)),
    );
    _buttonFadeIn = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.5, 1.0, curve: Curves.easeIn)),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onOkPressed() async {
    await GameData.markFirstLaunchDone();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const MainMenu(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.2,
                colors: [
                  Color.fromRGBO(26, 26, 62, 0.8),
                  const Color(0xFF0A0A1A),
                ],
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Decorative stars
                  Opacity(
                    opacity: _fadeIn.value,
                    child: const Text(
                      '✦ ✧ ✦',
                      style: TextStyle(
                        color: Color(0xFFFFD700),
                        fontSize: 24,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Main message
                  Opacity(
                    opacity: _fadeIn.value,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 30),
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Color.fromRGBO(255, 215, 0, 0.3),
                          width: 1,
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color.fromRGBO(26, 26, 62, 0.5),
                            Color.fromRGBO(13, 13, 43, 0.5),
                          ],
                        ),
                      ),
                      child: const Text(
                        'ابا عادل جرب اللعبة وانطيني رائيك',
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          color: Color(0xFFF5F5DC),
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          height: 1.8,
                          letterSpacing: 1.2,
                          shadows: [
                            Shadow(
                              color: Color(0xFFFFD700),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Opacity(
                    opacity: _fadeIn.value,
                    child: const Text(
                      '❤️',
                      style: TextStyle(fontSize: 30),
                    ),
                  ),
                  const SizedBox(height: 40),
                  // OK Button
                  Opacity(
                    opacity: _buttonFadeIn.value,
                    child: Transform.scale(
                      scale: 0.8 + (_buttonFadeIn.value * 0.2),
                      child: ElevatedButton(
                        onPressed: _buttonFadeIn.value > 0.5 ? _onOkPressed : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFD700),
                          foregroundColor: const Color(0xFF1A1A3E),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 60, vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 8,
                          shadowColor: Color.fromRGBO(255, 215, 0, 0.5),
                        ),
                        child: const Text(
                          'حسناً',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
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
}
