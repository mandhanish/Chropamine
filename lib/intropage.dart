import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'progress_manager.dart';
import 'welcomepage.dart';
import 'wheelpage.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final PageController _pageController = PageController();

  late Animation<double> _logoScale;
  late Animation<double> _logoRotate;
  late Animation<double> _titleFade;
  late Animation<Offset> _contentSlide;
  late Animation<double> _subtextFade;

  bool get _isLoggedIn => FirebaseAuth.instance.currentUser != null;

  @override
  void initState() {
    super.initState();

    // Jika sudah pernah login, sinkronkan data di latar belakang (aman meski offline)
    if (_isLoggedIn) {
      ProgressManager.syncFromCloud().catchError((_) {});
    }

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.35, curve: Curves.elasticOut),
      ),
    );

    _logoRotate = Tween<double>(begin: 0.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOutBack),
      ),
    );

    _titleFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.35, 0.55, curve: Curves.easeIn),
      ),
    );

    _contentSlide = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0.0, -0.15),
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.55, 0.75, curve: Curves.easeInOutCubic),
      ),
    );

    _subtextFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.75, 1.0, curve: Curves.easeIn),
      ),
    );

    // Jalankan animasi pembuka; navigasi selanjutnya dikendalikan lewat swipe up
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F5),
      body: PageView(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        physics: const BouncingScrollPhysics(),
        children: [
          _buildSplashPage(),
          _isLoggedIn ? const WheelPage() : const WelcomePage(),
        ],
      ),
    );
  }

  Widget _buildSplashPage() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFF5F5), // Merah pastel lembut
                Color(0xFFFFFBEB), // Kuning pastel hangat
                Color(0xFFECFDF5), // Hijau mint lembut
                Color(0xFFEFF6FF), // Biru langit lembut
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Column(
              children: [
                const Spacer(),
                SlideTransition(
                  position: _contentSlide,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.rotate(
                        angle: _logoRotate.value,
                        child: Transform.scale(
                          scale: _logoScale.value,
                          child: Image.asset(
                            'assets/logo.png',
                            width: 140,
                            height: 140,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.color_lens_rounded,
                              size: 110,
                              color: Colors.amber,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      FadeTransition(
                        opacity: _titleFade,
                        child: const Text(
                          'Chropamine',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E1E1E),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FadeTransition(
                        opacity: _subtextFade,
                        child: const Text(
                          'Stop doomscrolling and start skill-scrolling! Chropamine is \n the Gen Z app that turns color scheme learning into a visual,\n addictive minigame feed.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF5A5A60),
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                FadeTransition(
                  opacity: _subtextFade,
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Let's Start!",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 4),
                      Icon(
                        Icons.keyboard_arrow_up_rounded,
                        color: Colors.black54,
                      ),
                      Text(
                        '^ swipe',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF5A5A60),
                        ),
                      ),
                      SizedBox(height: 30),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}