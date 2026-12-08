import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'chropabot_page.dart';
import 'learnpage.dart';
import 'profilepage.dart';
import 'theme_manager.dart';

const List<Color> rybColors = [
  Color(0xFFE52020),
  Color(0xFFFF5722),
  Color(0xFFFF9800),
  Color(0xFFFFC107),
  Color(0xFFFFEB3B),
  Color(0xFF8BC34A),
  Color(0xFF4CAF50),
  Color(0xFF009688),
  Color(0xFF2196F3),
  Color(0xFF3F51B5),
  Color(0xFF9C27B0),
  Color(0xFFE91E63),
];

String colorToHex(Color color) {
  return '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
}

class SchemeConfig {
  final String title;
  final String quickTip;
  final String geometryType;
  final List<double> pointerAngles;

  const SchemeConfig({
    required this.title,
    required this.quickTip,
    required this.geometryType,
    required this.pointerAngles,
  });
}

final List<SchemeConfig> schemeList = [
  const SchemeConfig(
    title: 'Analogous',
    quickTip:
        'Warna-warna yang saling bersebelahan pada roda warna. Memberikan kesan harmonis dan nyaman.',
    geometryType: 'none',
    pointerAngles: [240, 270, 300],
  ),
  const SchemeConfig(
    title: 'Monochrome',
    quickTip:
        'Satu warna rona yang dieksplorasi hingga ke dalam lingkaran dengan berbagai tingkat kecerahan.',
    geometryType: 'mono',
    pointerAngles: [270],
  ),
  const SchemeConfig(
    title: 'Complement',
    quickTip:
        'Dua warna berhadapan langsung (180°) yang menghasilkan kontras visual paling tajam.',
    geometryType: 'complement',
    pointerAngles: [90, 270],
  ),
  const SchemeConfig(
    title: 'Triangle',
    quickTip:
        'Tiga titik segitiga seimbang (120°) yang membuat tampilan dinamis dan tetap stabil.',
    geometryType: 'triangle',
    pointerAngles: [270, 30, 150],
  ),
  const SchemeConfig(
    title: 'Square',
    quickTip:
        'Empat warna berjarak sama (90°) untuk variasi kategori data yang sangat kaya.',
    geometryType: 'square',
    pointerAngles: [270, 0, 90, 180],
  ),
  const SchemeConfig(
    title: 'Split Complement',
    quickTip:
        'Kombinasi satu warna dasar dengan dua warna yang mengapit warna komplementernya.',
    geometryType: 'split',
    pointerAngles: [270, 60, 120],
  ),
];

class WheelPage extends StatefulWidget {
  const WheelPage({super.key});

  @override
  State<WheelPage> createState() => _WheelPageState();
}

class _WheelPageState extends State<WheelPage> {
  int _currentSchemeIndex = 0;
  double _rotationAngle = 0.0;
  double _startDragAngle = 0.0;
  double _currentRotationBase = 0.0;
  bool _isDraggingWheel = false;

  // Indeks warna yang dipilih user sebagai warna utama (70%) pada contoh desain
  int _selectedPrimaryIndex = 1;

  // Controller untuk 3 slide contoh desain
  final PageController _designPageController = PageController();
  int _currentDesignSlide = 0;

  SchemeConfig get currentScheme => schemeList[_currentSchemeIndex];

  @override
  void dispose() {
    _designPageController.dispose();
    super.dispose();
  }

  Color _getColorAtAngle(double pointerDeg) {
    double rotDeg = _rotationAngle * 180 / math.pi;
    double effectiveDeg = (pointerDeg - rotDeg) % 360;
    if (effectiveDeg < 0) effectiveDeg += 360;
    int colorIndex = ((effectiveDeg + 15) ~/ 30) % 12;
    return rybColors[colorIndex];
  }

  List<Color> _getActivePaletteColors() {
    if (currentScheme.geometryType == 'mono') {
      final baseColor = _getColorAtAngle(270);
      final hsl = HSLColor.fromColor(baseColor);
      return [
        hsl.withLightness((hsl.lightness + 0.25).clamp(0.0, 0.95)).toColor(),
        baseColor,
        hsl.withLightness((hsl.lightness - 0.25).clamp(0.05, 1.0)).toColor(),
      ];
    }

    return currentScheme.pointerAngles
        .map((angle) => _getColorAtAngle(angle))
        .toList();
  }

  /// Menghitung pembagian warna 70% (Dominan), 20% (Sekunder), 10% (Aksen)
  /// berdasarkan lingkaran warna yang dipilih user.
  List<Color> _getAppliedDesignRoles(List<Color> palette) {
    final safePrimaryIdx = _selectedPrimaryIndex.clamp(0, palette.length - 1);
    final Color primary70 = palette[safePrimaryIdx];

    final List<Color> remaining = [];
    for (int i = 0; i < palette.length; i++) {
      if (i != safePrimaryIdx) remaining.add(palette[i]);
    }

    if (remaining.isEmpty) {
      return [primary70, primary70, primary70];
    } else if (remaining.length == 1) {
      final hsl = HSLColor.fromColor(remaining[0]);
      final accent10 = hsl
          .withLightness(
              hsl.lightness > 0.5 ? hsl.lightness - 0.2 : hsl.lightness + 0.2)
          .toColor();
      return [primary70, remaining[0], accent10];
    } else {
      return [primary70, remaining[0], remaining[1]];
    }
  }

  void _nextScheme() {
    if (_currentSchemeIndex < schemeList.length - 1) {
      setState(() {
        _currentSchemeIndex++;
        final len = _getActivePaletteColors().length;
        _selectedPrimaryIndex = len >= 3 ? 1 : 0;
      });
    }
  }

  void _prevScheme() {
    if (_currentSchemeIndex > 0) {
      setState(() {
        _currentSchemeIndex--;
        final len = _getActivePaletteColors().length;
        _selectedPrimaryIndex = len >= 3 ? 1 : 0;
      });
    }
  }

  void _cyclePrimaryColor(int paletteLength) {
    setState(() {
      _selectedPrimaryIndex = (_selectedPrimaryIndex + 1) % paletteLength;
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeColors = _getActivePaletteColors();
    final safeSelectedIdx =
        _selectedPrimaryIndex.clamp(0, activeColors.length - 1);
    final roleColors = _getAppliedDesignRoles(activeColors);
    final Color dominant70 = roleColors[0];
    final Color secondary20 = roleColors[1];
    final Color accent10 = roleColors[2];

    return ValueListenableBuilder<bool>(
      valueListenable: ThemeManager.isDarkMode,
      builder: (context, isDark, _) {
        final bgColor =
            isDark ? ThemeManager.darkBg : const Color(0xFFFFF6F6);
        final invertedPillBg = isDark ? Colors.white : const Color(0xFF1C1C1E);
        final invertedPillFg = isDark ? const Color(0xFF1C1C1E) : Colors.white;
        final disabledArrowBg = isDark ? Colors.white24 : Colors.black26;

        final surfaceCardBg = isDark
            ? ThemeManager.darkSurface
            : Colors.white.withValues(alpha: 0.90);
        final surfaceBorder =
            isDark ? ThemeManager.darkCardBorder : const Color(0xFFE9ECEF);
        final primaryText = isDark ? Colors.white : const Color(0xFF1C1C1E);
        final secondaryText = isDark ? Colors.white70 : Colors.black54;

        return Scaffold(
          extendBody: true,
          backgroundColor: bgColor,
          bottomNavigationBar: const CustomBottomNavBar(activeTab: 1),
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: isDark
                ? BoxDecoration(
                    color: ThemeManager.darkBg,
                  )
                : const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFFF6F6), // Merah pastel sangat lembut
                        Color(0xFFFFFCF0), // Kuning pastel hangat
                        Color(0xFFF0FDF6), // Hijau mint sangat tipis
                        Color(0xFFF2F7FF), // Biru langit sangat tipis
                      ],
                    ),
                  ),
            child: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                physics: _isDraggingWheel
                    ? const NeverScrollableScrollPhysics()
                    : const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(
                    left: 20, right: 20, top: 12, bottom: 115),
                child: Column(
                  children: [
                    // Header Top Bar: Kapsul Kiri Chropabot + Tombol Kanan Profile
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ChropabotPage(),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? ThemeManager.darkSurface
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: isDark
                                  ? Border.all(
                                      color: ThemeManager.darkCardBorder)
                                  : null,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black
                                      .withValues(alpha: isDark ? 0.25 : 0.08),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Image.asset(
                                  'assets/logo.png',
                                  width: 20,
                                  height: 20,
                                  fit: BoxFit.contain,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Chropabot',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: primaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ProfilePage(fromTab: 1),
                              ),
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: isDark
                                  ? ThemeManager.darkSurface
                                  : Colors.white,
                              shape: BoxShape.circle,
                              border: isDark
                                  ? Border.all(
                                      color: ThemeManager.darkCardBorder)
                                  : null,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black
                                      .withValues(alpha: isDark ? 0.25 : 0.08),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(6),
                            child: Icon(Icons.person,
                                size: 22, color: primaryText),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 36),

                    // Navigasi Skema Warna
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: _prevScheme,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: _currentSchemeIndex > 0
                                  ? invertedPillBg
                                  : disabledArrowBg,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.arrow_back,
                                size: 16,
                                color: _currentSchemeIndex > 0
                                    ? invertedPillFg
                                    : Colors.white60),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 170,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: invertedPillBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            currentScheme.title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: invertedPillFg,
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: _nextScheme,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color:
                                  _currentSchemeIndex < schemeList.length - 1
                                      ? invertedPillBg
                                      : disabledArrowBg,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.arrow_forward,
                                size: 16,
                                color: _currentSchemeIndex <
                                        schemeList.length - 1
                                    ? invertedPillFg
                                    : Colors.white60),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Indicator Dots Skema
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(schemeList.length, (index) {
                        return Container(
                          width: index == _currentSchemeIndex ? 12 : 5,
                          height: 5,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: index == _currentSchemeIndex
                                ? invertedPillBg
                                : (isDark
                                    ? Colors.white24
                                    : const Color(0xFFD1D5DB)),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 22),

                    // Color Wheel
                    Center(
                      child: SizedBox(
                        width: 265,
                        height: 265,
                        child: Listener(
                          onPointerDown: (_) {
                            if (!_isDraggingWheel) {
                              setState(() => _isDraggingWheel = true);
                            }
                          },
                          onPointerUp: (_) {
                            if (_isDraggingWheel) {
                              setState(() => _isDraggingWheel = false);
                            }
                          },
                          onPointerCancel: (_) {
                            if (_isDraggingWheel) {
                              setState(() => _isDraggingWheel = false);
                            }
                          },
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onPanStart: (details) {
                              const center = Offset(132.5, 132.5);
                              final touch = details.localPosition;
                              _startDragAngle = math.atan2(
                                  touch.dy - center.dy, touch.dx - center.dx);
                              _currentRotationBase = _rotationAngle;
                            },
                            onPanUpdate: (details) {
                              const center = Offset(132.5, 132.5);
                              final touch = details.localPosition;
                              final currentAngle = math.atan2(
                                  touch.dy - center.dy, touch.dx - center.dx);
                              setState(() {
                                _rotationAngle = _currentRotationBase +
                                    (currentAngle - _startDragAngle);
                              });
                            },
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Transform.rotate(
                                  angle: _rotationAngle,
                                  child: CustomPaint(
                                    size: const Size(265, 265),
                                    painter: FullWheelPainter(
                                      isMonochrome:
                                          currentScheme.geometryType == 'mono',
                                    ),
                                  ),
                                ),
                                CustomPaint(
                                  size: const Size(265, 265),
                                  painter: StaticIndicatorPainter(
                                    scheme: currentScheme,
                                    isDark: isDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Putar roda warna • Ketuk warna untuk terapkan ke desain',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white60 : Colors.black45,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Kartu Palette Colors + Simulasi Desain 70-20-10
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: surfaceCardBg,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: surfaceBorder),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black
                                .withValues(alpha: isDark ? 0.25 : 0.05),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Palette Colors',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: primaryText,
                                ),
                              ),
                              Text(
                                'Tap warna utama (70%)',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: secondaryText,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Lingkaran Pilihan Warna (Klik untuk jadikan Warna Utama 70%)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children:
                                List.generate(activeColors.length, (idx) {
                              final color = activeColors[idx];
                              final hex = colorToHex(color);
                              final bool isSelected = idx == safeSelectedIdx;

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedPrimaryIndex = idx;
                                  });
                                },
                                child: Column(
                                  children: [
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      padding: const EdgeInsets.all(3),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected
                                              ? primaryText
                                              : Colors.transparent,
                                          width: 2.2,
                                        ),
                                      ),
                                      child: Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: color,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color:
                                                  color.withValues(alpha: 0.35),
                                              blurRadius: 8,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                        child: isSelected
                                            ? Icon(
                                                Icons.check_rounded,
                                                size: 20,
                                                color:
                                                    color.computeLuminance() >
                                                            0.55
                                                        ? Colors.black87
                                                        : Colors.white,
                                              )
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      hex,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: isSelected
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: primaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 14),
                          Divider(height: 1, color: surfaceBorder),
                          const SizedBox(height: 10),
                          Text(
                            currentScheme.quickTip,
                            style: TextStyle(
                              fontSize: 11.5,
                              height: 1.4,
                              color: secondaryText,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // --- PREVIEW CONTOH DESAIN (3 SLIDE SWIPEABLE) ---
                          SizedBox(
                            height: 295,
                            child: PageView(
                              controller: _designPageController,
                              onPageChanged: (page) {
                                setState(() {
                                  _currentDesignSlide = page;
                                });
                              },
                              children: [
                                _buildDesignPosterSlide(
                                  dominant70: dominant70,
                                  secondary20: secondary20,
                                  accent10: accent10,
                                  slideIndex: 0,
                                ),
                                _buildDesignMobileUiSlide(
                                  dominant70: dominant70,
                                  secondary20: secondary20,
                                  accent10: accent10,
                                  slideIndex: 1,
                                ),
                                _buildDesignGeometricSlide(
                                  dominant70: dominant70,
                                  secondary20: secondary20,
                                  accent10: accent10,
                                  slideIndex: 2,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),

                          // --- BAR PROPORSI 70% - 20% - 10% ---
                          Row(
                            children: [
                              Expanded(
                                flex: 7,
                                child: _buildRatioPill(
                                  color: dominant70,
                                  label: '70%',
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                flex: 2,
                                child: _buildRatioPill(
                                  color: secondary20,
                                  label: '20%',
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                flex: 1,
                                child: _buildRatioPill(
                                  color: accent10,
                                  label: '10%',
                                  compact: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // --- TOMBOL TRY IT YOURSELF! (Ganti Giliran Warna Utama 70%) ---
                          Center(
                            child: SizedBox(
                              width: 195,
                              height: 36,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF00B140),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                onPressed: () =>
                                    _cyclePrimaryColor(activeColors.length),
                                child: const Text(
                                  'Try it Yourself!',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRatioPill({
    required Color color,
    required String label,
    bool compact = false,
  }) {
    final textColor =
        color.computeLuminance() > 0.58 ? Colors.black87 : Colors.white;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.visible,
        style: TextStyle(
          color: textColor,
          fontSize: compact ? 9.5 : 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSlideDots(int activeSlide) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (idx) {
        final bool isActive = idx == activeSlide;
        return Container(
          width: 7,
          height: 7,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? const Color(0xFF2C3E50) : Colors.white70,
          ),
        );
      }),
    );
  }

  /// Slide 1: Desain Poster Gelombang + Lorem Ipsum + Bintang 10%
  Widget _buildDesignPosterSlide({
    required Color dominant70,
    required Color secondary20,
    required Color accent10,
    required int slideIndex,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: dominant70,
        borderRadius: BorderRadius.circular(18),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _WaveRibbonPainter(color: secondary20),
              ),
            ),
            Positioned(
              right: -12,
              bottom: -14,
              child: Transform.rotate(
                angle: -0.25,
                child: CustomPaint(
                  size: const Size(125, 125),
                  painter: _RoundedStarPainter(color: accent10),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 85,
                    height: 16,
                    decoration: BoxDecoration(
                      color: secondary20,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 82),
                  Text(
                    'lorem ipsum',
                    style: TextStyle(
                      color: secondary20,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                  Text(
                    'lorem ipsum',
                    style: TextStyle(
                      color: secondary20.withValues(alpha: 0.9),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: 145,
                    height: 11,
                    decoration: BoxDecoration(
                      color: secondary20,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Container(
                    width: 115,
                    height: 11,
                    decoration: BoxDecoration(
                      color: secondary20,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const Spacer(),
                  _buildSlideDots(_currentDesignSlide),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Slide 2: Mockup UI Aplikasi Mobile (70% Latar, 20% Kartu Konten, 10% Tombol CTA)
  Widget _buildDesignMobileUiSlide({
    required Color dominant70,
    required Color secondary20,
    required Color accent10,
    required int slideIndex,
  }) {
    final textOnDominant =
        dominant70.computeLuminance() > 0.58 ? Colors.black87 : Colors.white;
    final textOnAccent =
        accent10.computeLuminance() > 0.58 ? Colors.black87 : Colors.white;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      decoration: BoxDecoration(
        color: dominant70,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: secondary20,
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 64,
                height: 12,
                decoration: BoxDecoration(
                  color: secondary20,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'UI Balance 70:20:10',
            style: TextStyle(
              color: textOnDominant,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: secondary20,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 110,
                  height: 10,
                  decoration: BoxDecoration(
                    color: dominant70.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 165,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dominant70.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: accent10,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Action 10%',
                style: TextStyle(
                  color: textOnAccent,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const Spacer(),
          _buildSlideDots(_currentDesignSlide),
        ],
      ),
    );
  }

  /// Slide 3: Editorial / Geometric Banner (70% Latar, 20% Lingkaran & Teks, 10% Badge Aksen)
  Widget _buildDesignGeometricSlide({
    required Color dominant70,
    required Color secondary20,
    required Color accent10,
    required int slideIndex,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: dominant70,
        borderRadius: BorderRadius.circular(18),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -25,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: secondary20,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              left: 22,
              bottom: 44,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent10,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: accent10,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'ACCENT 10%',
                      style: TextStyle(
                        color: accent10.computeLuminance() > 0.58
                            ? Colors.black87
                            : Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Visual\nHarmony',
                    style: TextStyle(
                      color: secondary20,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                    ),
                  ),
                  const Spacer(),
                  _buildSlideDots(_currentDesignSlide),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Painter Garis Gelombang 20% pada Slide Desain 1
class _WaveRibbonPainter extends CustomPainter {
  final Color color;
  _WaveRibbonPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18.0
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(-10, size.height * 0.30)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.16,
        size.width * 0.42,
        size.height * 0.26,
        size.width * 0.68,
        size.height * 0.18,
      )
      ..cubicTo(
        size.width * 0.85,
        size.height * 0.13,
        size.width * 0.88,
        size.height * 0.05,
        size.width + 10,
        size.height * 0.06,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WaveRibbonPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Painter Bentuk Bintang 5 Sudut Tumpul 10% pada Slide Desain 1
class _RoundedStarPainter extends CustomPainter {
  final Color color;
  _RoundedStarPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..strokeJoin = StrokeJoin.round;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final outerR = size.width * 0.48;
    final innerR = outerR * 0.46;

    final path = Path();
    for (int i = 0; i < 10; i++) {
      final r = i.isEven ? outerR : innerR;
      final angle = (i * 36 - 90) * math.pi / 180;
      final x = cx + r * math.cos(angle);
      final y = cy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _RoundedStarPainter oldDelegate) =>
      oldDelegate.color != color;
}

class FullWheelPainter extends CustomPainter {
  final bool isMonochrome;

  FullWheelPainter({required this.isMonochrome});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2;
    const strokeWidth = 32.0;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    for (int i = 0; i < 12; i++) {
      paint.color = rybColors[i];
      final startAngle = (i * 30 - 15) * math.pi / 180;
      const sweepAngle = (30 - 1.5) * math.pi / 180;
      canvas.drawArc(
        Rect.fromCircle(
            center: center, radius: outerRadius - (strokeWidth / 2)),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }

    if (isMonochrome) {
      final innerPaint = Paint()..style = PaintingStyle.stroke;
      const rings = 3;
      const ringWidth = 22.0;

      for (int r = 1; r <= rings; r++) {
        final radius =
            outerRadius - strokeWidth - (r * ringWidth) + (ringWidth / 2);
        innerPaint.strokeWidth = ringWidth - 1.5;

        for (int i = 0; i < 12; i++) {
          final hsl = HSLColor.fromColor(rybColors[i]);
          final adjustedColor = hsl
              .withLightness((hsl.lightness + (r * 0.14)).clamp(0.0, 0.95))
              .withSaturation((hsl.saturation - (r * 0.15)).clamp(0.1, 1.0))
              .toColor();

          innerPaint.color = adjustedColor;
          final startAngle = (i * 30 - 15) * math.pi / 180;
          const sweepAngle = (30 - 1.5) * math.pi / 180;
          canvas.drawArc(
            Rect.fromCircle(center: center, radius: radius),
            startAngle,
            sweepAngle,
            false,
            innerPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant FullWheelPainter oldDelegate) =>
      oldDelegate.isMonochrome != isMonochrome;
}

class StaticIndicatorPainter extends CustomPainter {
  final SchemeConfig scheme;
  final bool isDark;

  StaticIndicatorPainter({required this.scheme, this.isDark = false});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 32.0;

    final innerRadius = radius - strokeWidth - 6;
    final points = scheme.pointerAngles.map((deg) {
      final rad = deg * math.pi / 180;
      return Offset(
        center.dx + innerRadius * math.cos(rad),
        center.dy + innerRadius * math.sin(rad),
      );
    }).toList();

    final linePaint = Paint()
      ..color = (isDark ? Colors.white : const Color(0xFFE2E4E8))
          .withValues(alpha: isDark ? 0.85 : 0.95)
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final nodePaint = Paint()
      ..color = isDark ? const Color(0xFF181A20) : Colors.white
      ..style = PaintingStyle.fill;

    final nodeBorderPaint = Paint()
      ..color = isDark ? Colors.white : const Color(0xFFBDBDBD)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    if (scheme.geometryType != 'none' && scheme.geometryType != 'mono') {
      final path = Path()..addPolygon(points, true);
      canvas.drawPath(path, linePaint);
    }

    for (final p in points) {
      canvas.drawCircle(p, 9, nodePaint);
      canvas.drawCircle(p, 9, nodeBorderPaint);
    }

    if (scheme.geometryType == 'none') {
      final arcPaint = Paint()
        ..color = (isDark ? Colors.white : const Color(0xFFE2E4E8))
            .withValues(alpha: isDark ? 0.85 : 0.95)
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: innerRadius),
        (240 - 2) * math.pi / 180,
        64 * math.pi / 180,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant StaticIndicatorPainter oldDelegate) =>
      oldDelegate.scheme.title != scheme.title || oldDelegate.isDark != isDark;
}