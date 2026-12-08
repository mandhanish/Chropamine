import 'package:flutter/material.dart';

class GameLoadingOverlay extends StatefulWidget {
  final double
      progress; // 0.0 - 1.0 (bisa dikontrol timer/stream atau indeterminate)
  final String mascotAsset;
  final String barFillAsset;

  const GameLoadingOverlay({
    super.key,
    required this.progress,
    this.mascotAsset = 'assets/mascot.png', // sesuaikan nama file maskot
    this.barFillAsset =
        'assets/dopamine_bar.png', // sesuaikan nama file dopamine bar
  });

  @override
  State<GameLoadingOverlay> createState() => _GameLoadingOverlayState();
}

class _GameLoadingOverlayState extends State<GameLoadingOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const letters = ['L', 'o', 'a', 'd', 'i', 'n', 'g', '.', '.', '.'];
    final clampedProgress = widget.progress.clamp(0.05, 1.0);

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFF182232), // latar gelap senada game
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Gambar Maskot (ikut memantul halus)
          AnimatedBuilder(
            animation: _animController,
            builder: (context, child) {
              final dy = -6 * (0.5 - (_animController.value - 0.5).abs()) * 2;
              return Transform.translate(
                offset: Offset(0, dy),
                child: child,
              );
            },
            child: Image.asset(
              widget.mascotAsset,
              width: 140,
              height: 140,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 20),

          // Teks "Loading..." bergelombang per huruf
          AnimatedBuilder(
            animation: _animController,
            builder: (context, _) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(letters.length, (i) {
                  final phase =
                      (_animController.value * 2 * 3.14159) - (i * 0.45);
                  final offsetY = -5.0 * (phase.sin() > 0 ? phase.sin() : 0);
                  return Transform.translate(
                    offset: Offset(0, offsetY),
                    child: Text(
                      letters[i],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                  );
                }),
              );
            },
          ),
          const SizedBox(height: 18),

          // Loading Bar memakai asset dopamine_bar
          Container(
            width: 250,
            height: 28,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFF0E1520),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24, width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: clampedProgress,
                  heightFactor: 1.0,
                  child: Image.asset(
                    widget.barFillAsset,
                    fit: BoxFit.cover,
                    alignment: Alignment.centerLeft,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

extension on double {
  double sin() => _sinApprox(this);
}

double _sinApprox(double x) {
  // Pakai dart:math sin jika import 'dart:math' as math; ditambahkan di atas
  const pi = 3.141592653589793;
  x = (x + pi) % (2 * pi) - pi;
  final x2 = x * x;
  return x * (1 - x2 / 6 + (x2 * x2) / 120);
}
