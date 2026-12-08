import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'learnpage.dart';
import 'theme_manager.dart';

class TeamMemberData {
  final String name;
  final String role;
  final String assetPath;
  final Color cardColor;
  final Color badgeColor;
  final Color badgeTextColor;
  final String description;

  const TeamMemberData({
    required this.name,
    required this.role,
    required this.assetPath,
    required this.cardColor,
    required this.badgeColor,
    required this.badgeTextColor,
    required this.description,
  });
}

class AboutUsPage extends StatelessWidget {
  final int fromTab;

  const AboutUsPage({super.key, this.fromTab = 1});

  static const List<TeamMemberData> _teamMembers = [
    // Baris 1 Kiri
    TeamMemberData(
      name: 'Cinema ZDN',
      role: 'UI/UX Designer',
      assetPath: 'assets/cinem.png',
      cardColor: Color(0xFFE50914),
      badgeColor: Color(0xFF1DB954),
      badgeTextColor: Colors.white,
      description:
          'Merancang antarmuka pengguna (UI), pengalaman interaktif (UX), serta identitas visual aplikasi Chropamine agar ramah dan intuitif.',
    ),
    // Baris 1 Kanan
    TeamMemberData(
      name: 'Hilman Dhanish',
      role: 'Game-Developer',
      assetPath: 'assets/danis.png',
      cardColor: Color(0xFF17B2DC),
      badgeColor: Color(0xFFFAD02C),
      badgeTextColor: Color(0xFF1C1C1E),
      description:
          'Mengembangkan mekanik permainan interaktif, logika tantangan warna, serta integrasi gameplay yang menyenangkan di dalam Chropamine.',
    ),
    // Baris 2 Tengah
    TeamMemberData(
      name: 'Naufal Dzaki',
      role: 'Full Stack Dev',
      assetPath: 'assets/naufal.png',
      cardColor: Color(0xFFF6D336),
      badgeColor: Color(0xFF1DB954),
      badgeTextColor: Colors.white,
      description:
          'Membangun arsitektur aplikasi Flutter, sistem roda warna RYB, simulasi proporsi 70-20-10, serta integrasi backend Firebase & cloud sync.',
    ),
    // Baris 3 Kiri
    TeamMemberData(
      name: 'Agus Juhana, S.Pd., M.T.',
      role: 'Academic Lecturer',
      assetPath: 'assets/agus.png',
      cardColor: Color(0xFF17B2DC),
      badgeColor: Color(0xFFFAD02C),
      badgeTextColor: Color(0xFF1C1C1E),
      description:
          'Dosen pembimbing akademik yang memberikan arahan konsep, validasi keilmuan, serta pengawasan pengembangan proyek Chropamine.',
    ),
    // Baris 3 Kanan
    TeamMemberData(
      name: 'Abdillah Hanif',
      role: 'Academic Mentor',
      assetPath: 'assets/hanif.png',
      cardColor: Color(0xFFE50914),
      badgeColor: Color(0xFF1DB954),
      badgeTextColor: Colors.white,
      description:
          'Mentor akademik yang mendampingi proses perancangan, evaluasi teknis, dan penyempurnaan produk selama tahap pengembangan.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ThemeManager.isDarkMode,
      builder: (context, isDark, _) {
        final bgColor = isDark ? ThemeManager.darkBg : const Color(0xFFF7F7F7);
        final textColor = isDark ? Colors.white : const Color(0xFF1C1C1E);

        return Scaffold(
          extendBody: true,
          backgroundColor: bgColor,
          bottomNavigationBar: CustomBottomNavBar(activeTab: fromTab),
          body: Stack(
            children: [
              // Background Lingkaran Konsentris (berpusat di kartu tengah)
              Positioned.fill(
                child: CustomPaint(
                  painter: _ConcentricRingsPainter(isDark: isDark),
                ),
              ),

              SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(22, 10, 22, 115),
                  child: Column(
                    children: [
                      // Header: Tombol Back + Pil Hijau "The Team"
                      SizedBox(
                        height: 62,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  color: Colors.transparent,
                                  child: Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    size: 22,
                                    color: textColor,
                                  ),
                                ),
                              ),
                            ),
                            _buildTeamHeaderPill(),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Baris 1: Cinema ZDN (Kiri) & Hilman Dhanish (Kanan)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: _FlipTeamCard(member: _teamMembers[0]),
                          ),
                          const SizedBox(width: 22),
                          Expanded(
                            child: _FlipTeamCard(member: _teamMembers[1]),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Baris 2: Naufal Dzaki (Tengah)
                      FractionallySizedBox(
                        widthFactor: 0.47,
                        child: _FlipTeamCard(member: _teamMembers[2]),
                      ),
                      const SizedBox(height: 18),

                      // Baris 3: Agus Juhana (Kiri) & Abdillah Hanif (Kanan)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: _FlipTeamCard(member: _teamMembers[3]),
                          ),
                          const SizedBox(width: 22),
                          Expanded(
                            child: _FlipTeamCard(member: _teamMembers[4]),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Tap any card to flip & view role details',
                        style: TextStyle(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          color: isDark ? Colors.white54 : Colors.black45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTeamHeaderPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF14C858),
        borderRadius: BorderRadius.circular(18),
        border: const Border(
          bottom: BorderSide(
            color: Color(0xFF0E9641),
            width: 4,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF14C858).withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'The',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              height: 1.0,
            ),
          ),
          Text(
            'Team',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w900,
              height: 1.05,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _FlipTeamCard extends StatefulWidget {
  final TeamMemberData member;

  const _FlipTeamCard({required this.member});

  @override
  State<_FlipTeamCard> createState() => _FlipTeamCardState();
}

class _FlipTeamCardState extends State<_FlipTeamCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _rotationAnim;
  late final Animation<double> _zoomAnim;
  bool _isFlipped = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    // Putaran penuh 360 derajat (2 * pi)
    _rotationAnim = Tween<double>(
      begin: 0.0,
      end: 2 * math.pi,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutBack),
    );

    // Efek zoom membesar di tengah animasi lalu kembali normal
    _zoomAnim = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.14)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.14, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    if (_controller.isAnimating) return;
    setState(() {
      _isFlipped = !_isFlipped;
    });
    if (_isFlipped) {
      _controller.forward(from: 0.0);
    } else {
      _controller.reverse(from: 1.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleFlip,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final angle = _rotationAnim.value;
          final scale = _zoomAnim.value;

          // Sisi belakang ditampilkan setelah melewati setengah putaran (180 derajat / pi)
          // Sisi belakang muncul setelah melewati 270 derajat (1.5 * pi)
          // agar saat mencapai 360 derajat (2 * pi) posisinya tepat 0 (tidak terbalik)
          final showBack = angle >= 1.5 * math.pi;
          final displayAngle = showBack ? angle - (2 * math.pi) : angle;

          return Transform.scale(
            scale: scale,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0016)
                ..rotateY(displayAngle),
              child: AspectRatio(
                aspectRatio: 0.78,
                child: showBack ? _buildBackCard() : _buildFrontCard(),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Sisi Depan: Aset Gambar Kartu (cinem.png, danis.png, naufal.png, agus.png, hanif.png)
  Widget _buildFrontCard() {
    return Container(
      decoration: BoxDecoration(
        color: widget.member.cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.asset(
          widget.member.assetPath,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            // Fallback jika file gambar belum dimasukkan ke folder assets/
            return Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Icon(Icons.person_rounded,
                      size: 56, color: Colors.white),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: widget.member.badgeColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      widget.member.name,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: widget.member.badgeTextColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Sisi Belakang: Deskripsi Role & Kontribusi Anggota
  Widget _buildBackCard() {
    final isYellowCard = widget.member.cardColor == const Color(0xFFF6D336);
    final primaryTextColor =
        isYellowCard ? const Color(0xFF1C1C1E) : Colors.white;
    final bodyTextColor = isYellowCard
        ? const Color(0xFF1C1C1E).withValues(alpha: 0.88)
        : Colors.white.withValues(alpha: 0.94);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: widget.member.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.35),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: widget.member.cardColor.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badge Role + Ikon Flip
          Row(
            children: [
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: widget.member.badgeColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.member.role,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: widget.member.badgeTextColor,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.flip_camera_android_rounded,
                size: 14,
                color: primaryTextColor.withValues(alpha: 0.8),
              ),
            ],
          ),
          const SizedBox(height: 7),

          // Nama Anggota
          Text(
            widget.member.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: primaryTextColor,
              fontSize: 12.5,
              fontWeight: FontWeight.w900,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 6),

          // Deskripsi Tugas
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Text(
                widget.member.description,
                style: TextStyle(
                  color: bodyTextColor,
                  fontSize: 10.2,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Painter Lingkaran Konsentris Halus di Latar Belakang
class _ConcentricRingsPainter extends CustomPainter {
  final bool isDark;

  _ConcentricRingsPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    // Pusat lingkaran sejajar dengan kartu tengah (Naufal Dzaki)
    final center = Offset(size.width / 2, size.height * 0.49);

    final fillPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.03)
          : const Color(0xFFEDEDED).withValues(alpha: 0.65)
      ..style = PaintingStyle.fill;

    final ringPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.025)
          : const Color(0xFFE8E8E8).withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22;

    // Lingkaran tengah solid di belakang kartu Naufal
    canvas.drawCircle(center, size.width * 0.34, fillPaint);

    // Gelombang cincin konsentris keluar
    canvas.drawCircle(center, size.width * 0.52, ringPaint);
    canvas.drawCircle(center, size.width * 0.72, ringPaint);
    canvas.drawCircle(center, size.width * 0.92, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _ConcentricRingsPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}