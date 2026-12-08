import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'learnpage.dart';
import 'progress_manager.dart';
import 'unity_game_page.dart';

class LevelNodeData {
  final int level;
  final double centerYFactor;
  final double centerXFactor;
  final Color activeColor;
  final int requiredKeys;
  final bool isComingSoon;

  const LevelNodeData({
    required this.level,
    required this.centerYFactor,
    required this.centerXFactor,
    required this.activeColor,
    required this.requiredKeys,
    this.isComingSoon = false,
  });
}

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  int totalStars = 0;
  int availableKeys = 0;

  Map<int, bool> unlockedLevels = {
    1: false,
    2: false,
    3: false,
    4: false,
    5: false,
  };

  Map<int, int> levelStars = {
    1: 0,
    2: 0,
    3: 0,
    4: 0,
    5: 0,
  };

  // Titik tengah persis di setiap tikungan jalan kuning (Level 1 bawah -> Level 9 atas)
  final List<LevelNodeData> levels = const [
    LevelNodeData(
      level: 1,
      centerYFactor: 0.858,
      centerXFactor: 0.700,
      activeColor: Color(0xFFFF4136), // Merah
      requiredKeys: 2,
    ),
    LevelNodeData(
      level: 2,
      centerYFactor: 0.752,
      centerXFactor: 0.210,
      activeColor: Color(0xFFFFD230), // Kuning
      requiredKeys: 3,
    ),
    LevelNodeData(
      level: 3,
      centerYFactor: 0.660,
      centerXFactor: 0.750,
      activeColor: Color(0xFF1F8A70), // Hijau Tosca
      requiredKeys: 4,
    ),
    LevelNodeData(
      level: 4,
      centerYFactor: 0.562,
      centerXFactor: 0.230,
      activeColor: Color(0xFF0099E5), // Biru
      requiredKeys: 4,
    ),
    LevelNodeData(
      level: 5,
      centerYFactor: 0.472,
      centerXFactor: 0.750,
      activeColor: Color(0xFF7B2CBF), // Ungu
      requiredKeys: 5,
    ),
    // Level 6: di tikungan atas Level 5 -> Pop-up Coming Soon
    LevelNodeData(
      level: 6,
      centerYFactor: 0.376,
      centerXFactor: 0.245,
      activeColor: Colors.grey,
      requiredKeys: 999,
      isComingSoon: true,
    ),
    // Level 7 - 9: tertutup kabut awan bertahap
    LevelNodeData(
      level: 7,
      centerYFactor: 0.280,
      centerXFactor: 0.655,
      activeColor: Colors.grey,
      requiredKeys: 999,
      isComingSoon: true,
    ),
    LevelNodeData(
      level: 8,
      centerYFactor: 0.182,
      centerXFactor: 0.250,
      activeColor: Colors.grey,
      requiredKeys: 999,
      isComingSoon: true,
    ),
    LevelNodeData(
      level: 9,
      centerYFactor: 0.088,
      centerXFactor: 0.665,
      activeColor: Colors.grey,
      requiredKeys: 999,
      isComingSoon: true,
    ),
  ];

  // Tumpukan awan bertahap sampai benar-benar menutup batas paling atas (-0.06) tanpa celah hijau
  final List _cloudLayers = const [
    {'top': 0.315, 'opacity': 0.22, 'offsetX': -12.0, 'flip': false},
    {'top': 0.285, 'opacity': 0.35, 'offsetX': 14.0, 'flip': true},
    {'top': 0.255, 'opacity': 0.48, 'offsetX': -8.0, 'flip': false},
    {'top': 0.225, 'opacity': 0.62, 'offsetX': 10.0, 'flip': true},
    {'top': 0.190, 'opacity': 0.74, 'offsetX': -14.0, 'flip': false},
    {'top': 0.155, 'opacity': 0.84, 'offsetX': 12.0, 'flip': true},
    {'top': 0.120, 'opacity': 0.91, 'offsetX': -10.0, 'flip': false},
    {'top': 0.080, 'opacity': 0.96, 'offsetX': 14.0, 'flip': true},
    {'top': 0.040, 'opacity': 1.00, 'offsetX': -8.0, 'flip': false},
    {'top': 0.000, 'opacity': 1.00, 'offsetX': 10.0, 'flip': true},
    {'top': -0.035, 'opacity': 1.00, 'offsetX': -12.0, 'flip': false},
    {'top': -0.065, 'opacity': 1.00, 'offsetX': 0.0, 'flip': true},
  ];

  @override
  void initState() {
    super.initState();
    _refreshMapData();
  }

  Future<void> _refreshMapData() async {
    final data = await ProgressManager.getMapData();
    if (!mounted) return;
    setState(() {
      availableKeys = data['availableKeys'] as int;
      unlockedLevels = Map<int, bool>.from(data['unlocked'] as Map);
      levelStars = Map<int, int>.from(data['stars'] as Map);
      totalStars = data['totalStars'] as int;
    });
  }

  bool _isPreviousLevelFinished(int level) {
    if (level <= 1) return true;
    final prevUnlocked = unlockedLevels[level - 1] ?? false;
    final prevStars = levelStars[level - 1] ?? 0;
    return prevUnlocked && prevStars > 0;
  }

  void _onNodeTap(LevelNodeData data) {
    if (data.isComingSoon) {
      _showInfoLockedPopup(
        badgeTitle: 'Level ${data.level}',
        mainMessage: 'Coming Soon',
        subMessage: 'New levels are on the way!',
      );
      return;
    }

    if (!_isPreviousLevelFinished(data.level)) {
      _showInfoLockedPopup(
        badgeTitle: 'Level ${data.level}',
        mainMessage: 'Locked!',
        subMessage: 'Finish Level ${data.level - 1} first!',
      );
      return;
    }

    final isUnlocked = unlockedLevels[data.level] ?? false;
    if (!isUnlocked) {
      _showUnlockPopup(data);
    } else {
      _showPlayPopup(data);
    }
  }

  void _showInfoLockedPopup({
    required String badgeTitle,
    required String mainMessage,
    required String subMessage,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 18),
                padding: const EdgeInsets.fromLTRB(24, 42, 24, 24),
                width: 280,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD62C),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE0B400), width: 4),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xFFD4A800),
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      mainMessage,
                      style: const TextStyle(
                        color: Color(0xFFD90429),
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF5C4700),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: () => Navigator.pop(dialogContext),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF999999),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xFF707070),
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.lock_rounded,
                                color: Colors.white, size: 18),
                            SizedBox(width: 6),
                            Text(
                              'Locked',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4A800),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFEBC010), width: 2),
                ),
                child: Text(
                  badgeTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showUnlockPopup(LevelNodeData data) {
    final canUnlock = availableKeys >= data.requiredKeys;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 18),
                padding: const EdgeInsets.fromLTRB(24, 42, 24, 24),
                width: 280,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD62C),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE0B400), width: 4),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xFFD4A800),
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'need ${data.requiredKeys} keys',
                      style: const TextStyle(
                        color: Color(0xFFD90429),
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    GestureDetector(
                      onTap: canUnlock
                          ? () async {
                              final success =
                                  await ProgressManager.unlockMapLevel(
                                      data.level, data.requiredKeys);
                              if (success) {
                                await _refreshMapData();
                                if (dialogContext.mounted) {
                                  Navigator.pop(dialogContext);
                                }
                              }
                            }
                          : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 10),
                        decoration: BoxDecoration(
                          color: canUnlock
                              ? const Color(0xFF1F9D85)
                              : const Color(0xFF999999),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: canUnlock
                                  ? const Color(0xFF146B5A)
                                  : const Color(0xFF707070),
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Text(
                          'Unlock',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4A800),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFEBC010), width: 2),
                ),
                child: Text(
                  'Level ${data.level}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPlayPopup(LevelNodeData data) {
    final currentStars = levelStars[data.level] ?? 0;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 18),
                padding: const EdgeInsets.fromLTRB(24, 42, 24, 24),
                width: 280,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD62C),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE0B400), width: 4),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xFFD4A800),
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildPopupStar(currentStars >= 1, offset: 8),
                        const SizedBox(width: 8),
                        _buildPopupStar(currentStars >= 2, offset: 0),
                        const SizedBox(width: 8),
                        _buildPopupStar(currentStars >= 3, offset: 8),
                      ],
                    ),
                    const SizedBox(height: 24),
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(dialogContext);
                        _startLevelGame(data.level);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1F9D85),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xFF146B5A),
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Text(
                          'Play',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4A800),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFEBC010), width: 2),
                ),
                child: Text(
                  'Level ${data.level}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOutlinedStar({
    required bool isEarned,
    required double size,
    Color activeColor = const Color(0xFFFFD62C),
    Color emptyColor = const Color(0xFFD9AE00),
    Color outlineColor = const Color(0xFF7A5200),
    double strokeWidth = 2.5,
  }) {
    final Color fillColor = isEarned ? activeColor : emptyColor;

    return SizedBox(
      width: size + strokeWidth * 2,
      height: size + strokeWidth * 2,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (final offset in [
            Offset(-strokeWidth, 0),
            Offset(strokeWidth, 0),
            Offset(0, -strokeWidth),
            Offset(0, strokeWidth),
          ])
            Transform.translate(
              offset: offset,
              child: Icon(
                Icons.star_rounded,
                size: size,
                color: outlineColor,
              ),
            ),
          Icon(
            Icons.star_rounded,
            size: size,
            color: fillColor,
          ),
        ],
      ),
    );
  }

  Widget _buildPopupStar(bool isEarned, {double offset = 0}) {
    return Transform.translate(
      offset: Offset(0, offset),
      child: _buildOutlinedStar(
        isEarned: isEarned,
        size: 46,
        activeColor: const Color(0xFFFFB703),
        emptyColor: const Color(0xFFD9AE00),
        outlineColor: const Color(0xFF7A4900),
        strokeWidth: 3.0,
      ),
    );
  }

  Future<void> _startLevelGame(int level) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => UnityGamePage(level: level)),
    );
    await _refreshMapData(); // refresh bintang setelah kembali dari game
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFEDEDED),
      bottomNavigationBar: const CustomBottomNavBar(activeTab: 0),
      body: Stack(
        children: [
          // ClampingScrollPhysics mengunci batas scroll agar mentok pas di awan atas & jalan bawah tanpa membal
          SingleChildScrollView(
            reverse: true,
            physics: const ClampingScrollPhysics(),
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Image.asset(
                  'assets/long_map_bg.png',
                  width: screenWidth,
                  fit: BoxFit.fitWidth,
                ),
                Positioned.fill(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final double naturalMapHeight = constraints.maxHeight;
                      final double naturalMapWidth = constraints.maxWidth;

                      final double nodeDiameter = naturalMapWidth * 0.215;
                      const double starAreaHeight = 28.0;

                      return Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          // Node Level 1 - 9
                          ...levels.map((data) {
                            final isUnlocked = !data.isComingSoon &&
                                (unlockedLevels[data.level] ?? false);
                            final stars = levelStars[data.level] ?? 0;

                            final double circleCenterX =
                                naturalMapWidth * data.centerXFactor;
                            final double circleCenterY =
                                naturalMapHeight * data.centerYFactor;

                            final double boxLeft =
                                circleCenterX - (nodeDiameter / 2);
                            final double boxTop = circleCenterY -
                                (nodeDiameter / 2) -
                                starAreaHeight;

                            return Positioned(
                              top: boxTop,
                              left: boxLeft,
                              child: GestureDetector(
                                onTap: () => _onNodeTap(data),
                                child: SizedBox(
                                  width: nodeDiameter,
                                  height: nodeDiameter + starAreaHeight,
                                  child: Stack(
                                    alignment: Alignment.bottomCenter,
                                    children: [
                                      if (isUnlocked && stars > 0)
                                        Positioned(
                                          top: 0,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: List.generate(3, (index) {
                                              final bool earned = index < stars;
                                              return Transform.translate(
                                                offset: Offset(
                                                    0, index == 1 ? -4 : 0),
                                                child: _buildOutlinedStar(
                                                  isEarned: earned,
                                                  size: 24,
                                                  activeColor:
                                                      const Color(0xFFFFD62C),
                                                  emptyColor: Colors.black26,
                                                  outlineColor: earned
                                                      ? const Color(0xFF8A5A00)
                                                      : Colors.black38,
                                                  strokeWidth: 2.0,
                                                ),
                                              );
                                            }),
                                          ),
                                        ),
                                      isUnlocked
                                          ? Container(
                                              width: nodeDiameter,
                                              height: nodeDiameter,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: data.activeColor,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.45),
                                                  width: 3.5,
                                                ),
                                                boxShadow: const [
                                                  BoxShadow(
                                                    color: Colors.black26,
                                                    blurRadius: 6,
                                                    offset: Offset(0, 4),
                                                  ),
                                                ],
                                              ),
                                              child: Text(
                                                '${data.level}',
                                                style: TextStyle(
                                                  fontSize: nodeDiameter * 0.42,
                                                  fontWeight: FontWeight.w900,
                                                  color: Colors.black
                                                      .withValues(alpha: 0.35),
                                                ),
                                              ),
                                            )
                                          : Container(
                                              width: nodeDiameter,
                                              height: nodeDiameter,
                                              decoration: const BoxDecoration(
                                                shape: BoxShape.circle,
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black26,
                                                    blurRadius: 6,
                                                    offset: Offset(0, 4),
                                                  ),
                                                ],
                                              ),
                                              child: ClipOval(
                                                child: Image.asset(
                                                  'assets/node_locked.png',
                                                  width: nodeDiameter,
                                                  height: nodeDiameter,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),

                          // Tumpukan Kabut Awan Bertahap sampai menutupi puncak atas layar
                          ..._cloudLayers.map((layer) {
                            final double topRatio = layer['top'] as double;
                            final double opacityVal =
                                layer['opacity'] as double;
                            final double offsetX = layer['offsetX'] as double;
                            final bool flipHorizontal = layer['flip'] as bool;

                            return Positioned(
                              top: naturalMapHeight * topRatio,
                              left: -28 + offsetX,
                              right: -28 - offsetX,
                              child: IgnorePointer(
                                child: Opacity(
                                  opacity: opacityVal,
                                  child: Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.rotationY(
                                        flipHorizontal ? math.pi : 0),
                                    child: Image.asset(
                                      'assets/cloud.png',
                                      width: naturalMapWidth + 56,
                                      fit: BoxFit.fitWidth,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Status Bar Melayang di Pojok Kiri Atas
          Positioned(
            top: MediaQuery.of(context).padding.top + 14,
            left: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.star_rounded,
                      color: Color(0xFFFFD62C), size: 20),
                  const SizedBox(width: 4),
                  Text(
                    '$totalStars',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(Icons.vpn_key_rounded,
                      color: Color(0xFFFFD62C), size: 18),
                  const SizedBox(width: 4),
                  Text(
                    '$availableKeys',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
