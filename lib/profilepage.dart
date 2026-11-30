import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'learnpage.dart';
import 'progress_manager.dart';
import 'theme_manager.dart';

class ProfilePage extends StatefulWidget {
  final int fromTab;

  const ProfilePage({super.key, this.fromTab = 1});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _firstName = 'Naufal';
  String _lastName = 'Dzaki';
  String _gender = 'Male';
  String _age = '17';
  String _birthday = '23/07/06';
  int _avatarIndex = 0;

  int _currentLevel = 1;
  int _completedSchemes = 0;

  final List _avatarPresets = [
    {'icon': Icons.person_rounded, 'bg': const Color(0xFF2B2D42)},
    {'icon': Icons.face_retouching_natural, 'bg': const Color(0xFF1F9D85)},
    {'icon': Icons.palette_rounded, 'bg': const Color(0xFFFF4136)},
    {'icon': Icons.auto_awesome_rounded, 'bg': const Color(0xFF7B2CBF)},
    {'icon': Icons.emoji_emotions_rounded, 'bg': const Color(0xFFFFB703)},
    {'icon': Icons.pets_rounded, 'bg': const Color(0xFF0099E5)},
  ];

  @override
  void initState() {
    super.initState();
    _loadProfileAndProgress();
  }

  Future<void> _loadProfileAndProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final mapData = await ProgressManager.getMapData();
    final schemeKeys = await ProgressManager.getSchemeKeys();

    final unlockedRaw = mapData['unlocked'] as Map;
    int highestLevel = 1;
    for (int i = 1; i <= 5; i++) {
      if (unlockedRaw[i] == true) {
        highestLevel = i;
      }
    }

    int schemeDone = 0;
    if (schemeKeys is Map) {
      schemeKeys.forEach((_, val) {
        if ((val as int) > 0) schemeDone++;
      });
    }

    if (!mounted) return;
    setState(() {
      _firstName = prefs.getString('profile_first_name') ?? 'Naufal';
      _lastName = prefs.getString('profile_last_name') ?? 'Dzaki';
      _gender = prefs.getString('profile_gender') ?? 'Male';
      _age = prefs.getString('profile_age') ?? '17';
      _birthday = prefs.getString('profile_birthday') ?? '23/07/06';
      _avatarIndex = prefs.getInt('profile_avatar_index') ?? 0;
      _currentLevel = highestLevel;
      _completedSchemes = schemeDone;
    });
  }

  Future<void> _saveProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_first_name', _firstName);
    await prefs.setString('profile_last_name', _lastName);
    await prefs.setString('profile_gender', _gender);
    await prefs.setString('profile_age', _age);
    await prefs.setString('profile_birthday', _birthday);
    await prefs.setInt('profile_avatar_index', _avatarIndex);
  }

  void _showEditProfileSheet(bool isDark) {
    final firstController = TextEditingController(text: _firstName);
    final lastController = TextEditingController(text: _lastName);
    final ageController = TextEditingController(text: _age);
    final birthdayController = TextEditingController(text: _birthday);
    String selectedGender = _gender;
    int selectedAvatar = _avatarIndex;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? ThemeManager.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final textColor = isDark ? Colors.white : Colors.black87;
            final fieldBg =
                isDark ? const Color(0xFF2F3340) : const Color(0xFFF3F4F6);

            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Edit Profile',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Choose Avatar',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: textColor.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(_avatarPresets.length, (idx) {
                        final item = _avatarPresets[idx];
                        final isPicked = selectedAvatar == idx;
                        return GestureDetector(
                          onTap: () =>
                              setModalState(() => selectedAvatar = idx),
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: item['bg'] as Color,
                              borderRadius: BorderRadius.circular(14),
                              border: isPicked
                                  ? Border.all(
                                      color: const Color(0xFF38C172), width: 3)
                                  : null,
                            ),
                            child: Icon(
                              item['icon'] as IconData,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: firstController,
                            style: TextStyle(color: textColor),
                            decoration: InputDecoration(
                              labelText: 'First Name',
                              filled: true,
                              fillColor: fieldBg,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: lastController,
                            style: TextStyle(color: textColor),
                            decoration: InputDecoration(
                              labelText: 'Last Name',
                              filled: true,
                              fillColor: fieldBg,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: fieldBg,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedGender,
                                dropdownColor: isDark
                                    ? ThemeManager.darkSurface
                                    : Colors.white,
                                style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.w500,
                                ),
                                items: const [
                                  DropdownMenuItem(
                                      value: 'Male', child: Text('Male')),
                                  DropdownMenuItem(
                                      value: 'Female', child: Text('Female')),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setModalState(() => selectedGender = val);
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: ageController,
                            keyboardType: TextInputType.number,
                            style: TextStyle(color: textColor),
                            decoration: InputDecoration(
                              labelText: 'Age',
                              filled: true,
                              fillColor: fieldBg,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: birthdayController,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        labelText: 'Birthday (DD/MM/YY)',
                        filled: true,
                        fillColor: fieldBg,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF38C172),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () async {
                          setState(() {
                            _firstName = firstController.text.trim().isEmpty
                                ? 'Naufal'
                                : firstController.text.trim();
                            _lastName = lastController.text.trim();
                            _gender = selectedGender;
                            _age = ageController.text.trim().isEmpty
                                ? '17'
                                : ageController.text.trim();
                            _birthday = birthdayController.text.trim().isEmpty
                                ? '23/07/06'
                                : birthdayController.text.trim();
                            _avatarIndex = selectedAvatar;
                          });
                          await _saveProfileData();
                          if (sheetContext.mounted) {
                            Navigator.pop(sheetContext);
                          }
                        },
                        child: const Text(
                          'Save Changes',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Log out'),
        content: const Text('Are you sure you want to log out?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF3B30),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogCtx);
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: const Text('Log out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ThemeManager.isDarkMode,
      builder: (context, isDark, _) {
        final bgColor = isDark ? ThemeManager.darkBg : Colors.white;
        final textColor = isDark ? Colors.white : const Color(0xFF1C1C1E);
        final subTextColor =
            isDark ? Colors.white70 : const Color(0xFF555555);
        final cardColor =
            isDark ? ThemeManager.darkSurface : const Color(0xFFDCDCDC);
        final circleAccent = isDark
            ? Colors.white.withValues(alpha: 0.03)
            : const Color(0xFFF6F6F6);

        final currentAvatar =
            _avatarPresets[_avatarIndex.clamp(0, _avatarPresets.length - 1)];

        return Scaffold(
          extendBody: true,
          backgroundColor: bgColor,
          bottomNavigationBar: CustomBottomNavBar(activeTab: widget.fromTab),
          body: Stack(
            children: [
              Positioned(
                top: -40,
                left: -40,
                right: -40,
                child: Container(
                  height: 420,
                  decoration: BoxDecoration(
                    color: circleAccent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 110),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 22,
                            color: textColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: () => _showEditProfileSheet(isDark),
                            child: Container(
                              width: 118,
                              height: 132,
                              decoration: BoxDecoration(
                                color: currentAvatar['bg'] as Color,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: isDark
                                      ? ThemeManager.darkCardBorder
                                      : const Color(0xFFD8D8D8),
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.12),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                currentAvatar['icon'] as IconData,
                                size: 64,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _firstName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: textColor,
                                    height: 1.15,
                                  ),
                                ),
                                if (_lastName.isNotEmpty)
                                  Text(
                                    _lastName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      color: textColor,
                                      height: 1.15,
                                    ),
                                  ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    _buildMetaColumn('Gender', _gender,
                                        textColor, subTextColor),
                                    _buildMetaColumn(
                                        'Age', _age, textColor, subTextColor),
                                    _buildMetaColumn('Birthday', _birthday,
                                        textColor, subTextColor),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 11),
                        decoration: BoxDecoration(
                          color: const Color(0xFF42C97D),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'current level: $_currentLevel',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'scheme: $_completedSchemes/6',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),
                      Text(
                        'Profile',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          children: [
                            _buildMenuTile(
                              icon: Icons.account_circle_outlined,
                              title: 'Edit profile',
                              textColor: textColor,
                              onTap: () => _showEditProfileSheet(isDark),
                            ),
                            _buildMenuTile(
                              icon: isDark
                                  ? Icons.light_mode_outlined
                                  : Icons.dark_mode_outlined,
                              title: 'Dark/Light mode',
                              textColor: textColor,
                              trailingText: isDark ? 'Dark' : 'Light',
                              onTap: () async {
                                await ThemeManager.toggleTheme();
                              },
                            ),
                            _buildMenuTile(
                              icon: Icons.logout_rounded,
                              title: 'Log out',
                              textColor: textColor,
                              onTap: _confirmLogout,
                            ),
                          ],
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

  Widget _buildMetaColumn(
      String label, String value, Color titleColor, Color subColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: subColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            color: titleColor,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required Color textColor,
    required VoidCallback onTap,
    String? trailingText,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            Icon(icon, size: 24, color: textColor),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText,
                style: TextStyle(
                  fontSize: 12,
                  color: textColor.withValues(alpha: 0.6),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Icon(Icons.chevron_right_rounded, size: 24, color: textColor),
          ],
        ),
      ),
    );
  }
}