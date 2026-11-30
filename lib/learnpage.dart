import 'package:flutter/material.dart';
import 'learningpage.dart';
import 'mappage.dart';
import 'profilepage.dart';
import 'progress_manager.dart';
import 'theme_manager.dart';
import 'wheelpage.dart';
import 'chropabot_page.dart';

class HarmonyItem {
  final String title;
  final String description;
  final Color primaryColor;
  final Color secondaryColor;

  const HarmonyItem({
    required this.title,
    required this.description,
    required this.primaryColor,
    required this.secondaryColor,
  });
}

final List<HarmonyItem> harmonyList = [
  const HarmonyItem(
    title: 'Analogous',
    description:
        'Warna-warna yang saling berdampingan pada roda warna. Memberikan kesan harmonis dan nyaman dilihat.',
    primaryColor: Color(0xFFFF3B30),
    secondaryColor: Color(0xFFFF9500),
  ),
  const HarmonyItem(
    title: 'Monochrome',
    description:
        'Kombinasi saturasi dan kecerahan yang berbeda dari satu warna dasar.',
    primaryColor: Color(0xFFFFCC00),
    secondaryColor: Color(0xFFFFD60A),
  ),
  const HarmonyItem(
    title: 'Complement',
    description:
        'Dua warna yang saling berhadapan secara diagonal pada color wheel.',
    primaryColor: Color(0xFF34C759),
    secondaryColor: Color(0xFF30D158),
  ),
  const HarmonyItem(
    title: 'Triangle',
    description:
        'Tiga warna yang membentuk segitiga sama sisi pada lingkaran warna.',
    primaryColor: Color(0xFF00C7BE),
    secondaryColor: Color(0xFF32ADE6),
  ),
  const HarmonyItem(
    title: 'Square',
    description:
        'Empat warna yang tersebar seimbang dalam bentuk bujur sangkar.',
    primaryColor: Color(0xFF7856FF),
    secondaryColor: Color(0xFF5E5CE6),
  ),
  const HarmonyItem(
    title: 'Split Complement',
    description:
        'Kombinasi warna dasar dengan dua warna di sebelah warna komplementernya.',
    primaryColor: Color(0xFFFF453A),
    secondaryColor: Color(0xFFFF6961),
  ),
];

class LearnPage extends StatefulWidget {
  const LearnPage({super.key});

  @override
  State<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  int? expandedIndex;
  int _availableKeys = 0;

  final Map<String, int> _schemeKeysMap = {
    'Analogous': 0,
    'Monochrome': 0,
    'Complement': 0,
    'Triangle': 0,
    'Square': 0,
    'Split Complement': 0,
  };

  int get totalKeys => _availableKeys;

  @override
  void initState() {
    super.initState();
    _loadKeysData();
  }

  Future<void> _loadKeysData() async {
    final savedMap = await ProgressManager.getSchemeKeys();
    final available = await ProgressManager.getAvailableKeys();
    if (!mounted) return;
    setState(() {
      _schemeKeysMap.addAll(savedMap);
      _availableKeys = available;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ThemeManager.isDarkMode,
      builder: (context, isDark, _) {
        final bgColor = isDark ? ThemeManager.darkBg : Colors.white;
        final pillBg = isDark ? ThemeManager.darkSurface : Colors.white;
        final keyPillBg =
            isDark ? ThemeManager.darkSurface : const Color(0xFFF1F2F4);
        final textColor = isDark ? Colors.white : Colors.black87;

        return Scaffold(
          extendBody: true,
          backgroundColor: bgColor,
          bottomNavigationBar: const CustomBottomNavBar(activeTab: 2),
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(
                  left: 20, right: 20, top: 12, bottom: 110),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Kapsul Kiri -> Tombol Membuka Halaman Chropabot AI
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
                            color: pillBg,
                            borderRadius: BorderRadius.circular(20),
                            border: isDark
                                ? Border.all(color: ThemeManager.darkCardBorder)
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
                                  color: textColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: keyPillBg,
                              borderRadius: BorderRadius.circular(16),
                              border: isDark
                                  ? Border.all(
                                      color: ThemeManager.darkCardBorder)
                                  : null,
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.vpn_key_rounded,
                                    size: 16, color: Color(0xFFFFB300)),
                                const SizedBox(width: 4),
                                Text(
                                  '$totalKeys Keys',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: textColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const ProfilePage(fromTab: 2),
                                ),
                              );
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: pillBg,
                                shape: BoxShape.circle,
                                border: isDark
                                    ? Border.all(
                                        color: ThemeManager.darkCardBorder)
                                    : null,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                        alpha: isDark ? 0.25 : 0.08),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(6),
                              child: Icon(Icons.person,
                                  size: 22, color: textColor),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 86),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: harmonyList.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = harmonyList[index];
                      final isExpanded = expandedIndex == index;

                      return HarmonyCard(
                        item: item,
                        isExpanded: isExpanded,
                        earnedKeys: _schemeKeysMap[item.title] ?? 0,
                        onTap: () {
                          setState(() {
                            expandedIndex = isExpanded ? null : index;
                          });
                        },
                        onLearnTap: () async {
                          final currentKeys = _schemeKeysMap[item.title] ?? 0;
                          final resultKeys = await Navigator.push<int>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LearningPage(
                                item: item,
                                alreadyEarnedKeys: currentKeys,
                              ),
                            ),
                          );

                          if (resultKeys != null) {
                            await ProgressManager.updateSchemeKeys(
                                item.title, resultKeys);
                            await _loadKeysData();
                          }
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class HarmonyCard extends StatelessWidget {
  final HarmonyItem item;
  final bool isExpanded;
  final int earnedKeys;
  final VoidCallback onTap;
  final VoidCallback onLearnTap;

  const HarmonyCard({
    super.key,
    required this.item,
    required this.isExpanded,
    required this.earnedKeys,
    required this.onTap,
    required this.onLearnTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: item.primaryColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: item.primaryColor.withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: CustomPaint(
            painter: CardArcPainter(color: item.secondaryColor),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          if (earnedKeys > 0) ...[
                            const SizedBox(width: 8),
                            Icon(
                              Icons.vpn_key_rounded,
                              size: 14,
                              color: earnedKeys >= 3
                                  ? Colors.amberAccent
                                  : Colors.white70,
                            ),
                            Text(
                              ' $earnedKeys/3',
                              style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ],
                      ),
                      Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: Colors.white,
                      ),
                    ],
                  ),
                  if (isExpanded) ...[
                    const SizedBox(height: 8),
                    Text(
                      item.description,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 22, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: onLearnTap,
                      child: const Text(
                        'Learn',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CardArcPainter extends CustomPainter {
  final Color color;
  CardArcPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 35;

    final center = Offset(size.width * 0.75, size.height * 1.1);
    canvas.drawCircle(center, 90, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Floating Pill Bottom Navigation Bar dengan Curved Notch (Otomatis Invert di Dark Mode)
class CustomBottomNavBar extends StatefulWidget {
  final int activeTab;

  const CustomBottomNavBar({super.key, this.activeTab = 2});

  @override
  State<CustomBottomNavBar> createState() => _CustomBottomNavBarState();
}

class _CustomBottomNavBarState extends State<CustomBottomNavBar> {
  late int _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.activeTab;
  }

  Future<void> _onTabTap(int targetTab) async {
    if (_selectedTab == targetTab) return;

    setState(() {
      _selectedTab = targetTab;
    });

    await Future.delayed(const Duration(milliseconds: 240));
    if (!mounted) return;

    Widget targetPage;
    if (targetTab == 0) {
      targetPage = const MapPage();
    } else if (targetTab == 1) {
      targetPage = const WheelPage();
    } else {
      targetPage = const LearnPage();
    }

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => targetPage,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ThemeManager.isDarkMode,
      builder: (context, isDark, _) {
        final bool useLightNav = isDark && widget.activeTab != 0;
        final Color navBgColor =
            useLightNav ? Colors.white : const Color(0xFF1C1C1E);
        final Color activeIconColor =
            useLightNav ? const Color(0xFF1C1C1E) : Colors.white;
        final Color inactiveIconColor =
            useLightNav ? Colors.black54 : Colors.white70;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 16),
            child: SizedBox(
              height: 76,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: _selectedTab.toDouble()),
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                builder: (context, animatedIndex, child) {
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final double width = constraints.maxWidth;
                      const double barHeight = 58.0;
                      const double topOffset = 18.0;
                      const double circleRadius = 24.0;
                      const double notchRadius = 31.0;

                      final double leftCenter = width * 0.18;
                      final double midCenter = width * 0.50;
                      final double rightCenter = width * 0.82;

                      double currentCenterX;
                      if (animatedIndex <= 1.0) {
                        currentCenterX = leftCenter +
                            (midCenter - leftCenter) * animatedIndex;
                      } else {
                        currentCenterX = midCenter +
                            (rightCenter - midCenter) * (animatedIndex - 1.0);
                      }

                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            top: topOffset,
                            left: 0,
                            right: 0,
                            height: barHeight,
                            child: CustomPaint(
                              painter: _NotchedNavPainter(
                                notchCenterX: currentCenterX,
                                notchRadius: notchRadius,
                                navColor: navBgColor,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 2,
                            left: currentCenterX - circleRadius,
                            child: Container(
                              width: circleRadius * 2,
                              height: circleRadius * 2,
                              decoration: BoxDecoration(
                                color: navBgColor,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.22),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          _buildTabItem(
                            index: 0,
                            centerX: leftCenter,
                            animatedIndex: animatedIndex,
                            activeIcon: Icons.sports_esports_rounded,
                            inactiveIcon: Icons.sports_esports_outlined,
                            activeColor: activeIconColor,
                            inactiveColor: inactiveIconColor,
                          ),
                          _buildTabItem(
                            index: 1,
                            centerX: midCenter,
                            animatedIndex: animatedIndex,
                            activeIcon: Icons.donut_small_rounded,
                            inactiveIcon: Icons.donut_large_rounded,
                            activeColor: activeIconColor,
                            inactiveColor: inactiveIconColor,
                          ),
                          _buildTabItem(
                            index: 2,
                            centerX: rightCenter,
                            animatedIndex: animatedIndex,
                            activeIcon: Icons.menu_book_rounded,
                            inactiveIcon: Icons.menu_book_outlined,
                            activeColor: activeIconColor,
                            inactiveColor: inactiveIconColor,
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTabItem({
    required int index,
    required double centerX,
    required double animatedIndex,
    required IconData activeIcon,
    required IconData inactiveIcon,
    required Color activeColor,
    required Color inactiveColor,
  }) {
    final double activeProgress =
        (1.0 - (animatedIndex - index).abs()).clamp(0.0, 1.0);
    final bool isSelected = activeProgress > 0.5;
    final double iconTop = 35.0 - (21.0 * activeProgress);

    return Positioned(
      top: 0,
      left: centerX - 32,
      width: 64,
      height: 76,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _onTabTap(index),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              top: iconTop,
              child: Icon(
                isSelected ? activeIcon : inactiveIcon,
                color: isSelected ? activeColor : inactiveColor,
                size: isSelected ? 24 : 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotchedNavPainter extends CustomPainter {
  final double notchCenterX;
  final double notchRadius;
  final Color navColor;

  _NotchedNavPainter({
    required this.notchCenterX,
    required this.notchRadius,
    required this.navColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double h = size.height;
    final double w = size.width;
    final double cornerR = h / 2;

    const double shoulder = 12.0;
    final double startX =
        (notchCenterX - notchRadius - shoulder).clamp(cornerR, w - cornerR);
    final double endX =
        (notchCenterX + notchRadius + shoulder).clamp(cornerR, w - cornerR);

    final Path path = Path()
      ..moveTo(cornerR, 0)
      ..lineTo(startX, 0)
      ..cubicTo(
        notchCenterX - notchRadius - 2,
        0,
        notchCenterX - notchRadius,
        4,
        notchCenterX - notchRadius,
        10,
      )
      ..arcToPoint(
        Offset(notchCenterX + notchRadius, 10),
        radius: Radius.circular(notchRadius),
        clockwise: false,
      )
      ..cubicTo(
        notchCenterX + notchRadius,
        4,
        notchCenterX + notchRadius + 2,
        0,
        endX,
        0,
      )
      ..lineTo(w - cornerR, 0)
      ..arcToPoint(
        Offset(w - cornerR, h),
        radius: Radius.circular(cornerR),
        clockwise: true,
      )
      ..lineTo(cornerR, h)
      ..arcToPoint(
        Offset(cornerR, 0),
        radius: Radius.circular(cornerR),
        clockwise: true,
      )
      ..close();

    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.35), 10, true);

    final Paint paint = Paint()
      ..color = navColor
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _NotchedNavPainter oldDelegate) {
    return oldDelegate.notchCenterX != notchCenterX ||
        oldDelegate.notchRadius != notchRadius ||
        oldDelegate.navColor != navColor;
  }
}