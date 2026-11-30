import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'theme_manager.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

class ChropabotPage extends StatefulWidget {
  const ChropabotPage({super.key});

  @override
  State<ChropabotPage> createState() => _ChropabotPageState();
}

class _ChropabotPageState extends State<ChropabotPage> {
  // API Key Google AI Studio (akun khusus project)
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');

  // Pengaturan kuota harian & batas token per respons
  static const int _dailyMessageLimit = 15;
  static const int _maxOutputTokens = 350;
  static const int _maxInputChars = 220;

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isLoading = false;
  bool _showGuideCard = true;
  int _usedMessagesToday = 0;

  final List<ChatMessage> _messages = [
    ChatMessage(
      text:
          'Halo! Aku Chropabot, asisten warna Chropamine kamu.\n\nBaca panduan singkat di atas untuk info kuota token, lalu ketik pertanyaan seputar kombinasi warna atau pilih saran cepat di bawah!',
      isUser: false,
      timestamp: DateTime.now(),
    ),
  ];

  // Jawaban instan lokal untuk 4 Quick Prompts (0 token terpakai)
  static const Map<String, String> _cachedQuickReplies = {
    'Palet ceria untuk poster edukasi':
        'Berikut palet 3 warna ceria yang pas untuk poster edukasi:\n\n'
            '1. **Kuning Cerah (`#FFD230`)** — Menarik perhatian dan memberi kesan energik.\n'
            '2. **Biru Langit (`#2196F3`)** — Memberi rasa percaya, jelas, dan mudah dibaca.\n'
            '3. **Merah Koral (`#FF4136`)** — Cocok sebagai aksen judul atau tombol penting.',
    'Warna yang cocok dengan #3F51B5':
        'Untuk biru indigo **`#3F51B5`**, berikut 3 padanan paling harmonis:\n\n'
            '1. **Kuning Emas (`#FFC107`)** — Kontras komplementer yang bikin desain hidup.\n'
            '2. **Biru Muda (`#2196F3`)** — Harmoni *Analogous* yang lembut dan profesional.\n'
            '3. **Putih Gading (`#F8F9FA`)** — Menjaga ruang baca tetap bersih dan lega.',
    'Bedanya Split Complement & Triangle':
        'Perbedaan utamanya ada pada jarak sudut di roda warna:\n\n'
            '• **Triangle (Triadic):** Tiga warna berjarak sama rata (**120°**), menghasilkan kontras yang seimbang dan penuh warna.\n'
            '• **Split Complement:** Satu warna utama dipadukan dengan **dua warna yang mengapit lawan langsungnya**, sehingga kontrasnya tetap kuat namun lebih lembut di mata.',
    'Contoh aturan warna 70-20-10':
        'Pembagian rasio **70% - 20% - 10%** menjaga desain tetap rapi:\n\n'
            '• **70% Dominan (`#F4F6F9` atau `#3F51B5`):** Warna latar belakang utama yang mendominasi area desain.\n'
            '• **20% Sekunder (`#2196F3`):** Warna kartu konten, ilustrasi, atau sub-judul.\n'
            '• **10% Aksen (`#FF9800`):** Warna tombol utama (*Call to Action*) atau ikon sorotan.',
  };

  List<String> get _quickPrompts => _cachedQuickReplies.keys.toList();

  int get _remainingQuota =>
      (_dailyMessageLimit - _usedMessagesToday).clamp(0, _dailyMessageLimit);

  @override
  void initState() {
    super.initState();
    _loadDailyQuota();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  Future<void> _loadDailyQuota() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDate = prefs.getString('chropabot_quota_date') ?? '';
    final today = _todayKey();

    if (savedDate != today) {
      await prefs.setString('chropabot_quota_date', today);
      await prefs.setInt('chropabot_used_count', 0);
      if (!mounted) return;
      setState(() {
        _usedMessagesToday = 0;
      });
    } else {
      final count = prefs.getInt('chropabot_used_count') ?? 0;
      if (!mounted) return;
      setState(() {
        _usedMessagesToday = count;
      });
    }
  }

  Future<void> _incrementDailyQuota() async {
    final prefs = await SharedPreferences.getInstance();
    final nextCount = _usedMessagesToday + 1;
    await prefs.setString('chropabot_quota_date', _todayKey());
    await prefs.setInt('chropabot_used_count', nextCount);
    if (!mounted) return;
    setState(() {
      _usedMessagesToday = nextCount;
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || _isLoading) return;

    // Jika pertanyaan berasal dari tombol Quick Prompts, gunakan jawaban instan (hemat 100% token)
    if (_cachedQuickReplies.containsKey(text)) {
      _inputController.clear();
      setState(() {
        _messages.add(ChatMessage(
          text: text,
          isUser: true,
          timestamp: DateTime.now(),
        ));
        _messages.add(ChatMessage(
          text: _cachedQuickReplies[text]!,
          isUser: false,
          timestamp: DateTime.now(),
        ));
      });
      _scrollToBottom();
      return;
    }

    if (_remainingQuota <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Kuota harian Chropabot (15 pesan/hari) sudah habis. Coba lagi besok ya!'),
        ),
      );
      return;
    }

    _inputController.clear();
    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isUser: true,
        timestamp: DateTime.now(),
      ));
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final reply = await _callGeminiApi(text);
      await _incrementDailyQuota();
      if (!mounted) return;
      setState(() {
        _messages.add(ChatMessage(
          text: reply,
          isUser: false,
          timestamp: DateTime.now(),
        ));
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add(ChatMessage(
          text:
              'Maaf, koneksi ke Chropabot sedang terganggu. Pastikan internet aktif dan API Key valid.\n($e)',
          isUser: false,
          timestamp: DateTime.now(),
        ));
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        _scrollToBottom();
      }
    }
  }

  Future<String> _callGeminiApi(String userPrompt) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$_apiKey',
    );

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'systemInstruction': {
          'parts': [
            {
              'text':
                  'Kamu adalah Chropabot (Chropamine Bot), asisten AI khusus teori warna dan kombinasi warna di aplikasi Chropamine. '
                  'BATASAN KETAT: Kamu HANYA boleh menjawab pertanyaan yang berkaitan dengan warna, palet warna, komposisi warna, kode HEX/RGB, harmoni warna (Analogous, Monochrome, Complement, Triangle, Square, Split Complement), psikologi warna, dan penerapan warna pada desain/UI. '
                  'Jika pengguna bertanya di luar topik warna (misalnya coding umum, matematika, tugas sekolah non-warna, resep, curhat, politik, atau topik umum lainnya), TOLAK dengan sopan dalam 1-2 kalimat singkat dan arahkan kembali untuk bertanya seputar warna. '
                  'Gaya jawaban: Bahasa Indonesia yang ramah, langsung ke inti, ringkas (maksimal 3 poin atau 2 paragraf pendek), dan selalu sertakan kode HEX (contoh: #FF3B30) saat merekomendasikan warna.'
            }
          ]
        },
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': userPrompt}
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.4,
          'maxOutputTokens': _maxOutputTokens,
        },
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = data['candidates'] as List?;
      if (candidates != null && candidates.isNotEmpty) {
        final content = candidates[0]['content'] as Map<String, dynamic>?;
        final parts = content?['parts'] as List?;
        if (parts != null && parts.isNotEmpty) {
          return (parts[0]['text'] as String?)?.trim() ??
              'Tidak ada jawaban dari Chropabot.';
        }
      }
      return 'Chropabot tidak mengembalikan teks.';
    } else {
      throw 'HTTP ${response.statusCode}: ${response.body}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ThemeManager.isDarkMode,
      builder: (context, isDark, _) {
        final bgColor = isDark ? ThemeManager.darkBg : const Color(0xFFF7F8FA);
        final surfaceColor = isDark ? ThemeManager.darkSurface : Colors.white;
        final borderColor =
            isDark ? ThemeManager.darkCardBorder : const Color(0xFFE5E7EB);
        final primaryText = isDark ? Colors.white : const Color(0xFF1C1C1E);
        final secondaryText = isDark ? Colors.white70 : Colors.black54;

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: surfaceColor,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded,
                  size: 18, color: primaryText),
              onPressed: () => Navigator.pop(context),
            ),
            titleSpacing: 0,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFFFF3B30),
                        Color(0xFFFFCC00),
                        Color(0xFF34C759),
                        Color(0xFF2196F3),
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: 13,
                    backgroundColor: surfaceColor,
                    child: Image.asset(
                      'assets/logo.png',
                      width: 18,
                      height: 18,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chropabot',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: primaryText,
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: Color(0xFF34C759),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Color AI Assistant',
                          style: TextStyle(
                            fontSize: 11,
                            color: secondaryText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              // Indikator Sisa Kuota Harian
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _remainingQuota > 3
                      ? const Color(0xFF1F8A70).withValues(alpha: 0.14)
                      : const Color(0xFFFF3B30).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bolt_rounded,
                      size: 14,
                      color: _remainingQuota > 3
                          ? const Color(0xFF1F8A70)
                          : const Color(0xFFFF3B30),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '$_remainingQuota/$_dailyMessageLimit',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: _remainingQuota > 3
                            ? const Color(0xFF1F8A70)
                            : const Color(0xFFFF3B30),
                      ),
                    ),
                  ],
                ),
              ),
              // Tombol Buka/Tutup Panduan AI
              IconButton(
                tooltip: 'Panduan & Info Token',
                icon: Icon(
                  _showGuideCard
                      ? Icons.info_rounded
                      : Icons.info_outline_rounded,
                  color: const Color(0xFF7856FF),
                  size: 22,
                ),
                onPressed: () {
                  setState(() {
                    _showGuideCard = !_showGuideCard;
                  });
                },
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(3),
              child: Container(
                height: 3,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFFF3B30),
                      Color(0xFFFF9500),
                      Color(0xFFFFCC00),
                      Color(0xFF34C759),
                      Color(0xFF2196F3),
                      Color(0xFF7856FF),
                    ],
                  ),
                ),
              ),
            ),
          ),
          body: Column(
            children: [
              // Daftar Pesan Chat + Kartu Panduan di Paling Atas
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  itemCount: 1 + _messages.length + (_isLoading ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _buildGuideBanner(
                        isDark: isDark,
                        surfaceColor: surfaceColor,
                        borderColor: borderColor,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                      );
                    }

                    final msgIndex = index - 1;
                    if (_isLoading && msgIndex == _messages.length) {
                      return _buildTypingBubble(
                          surfaceColor, borderColor, primaryText);
                    }
                    final msg = _messages[msgIndex];
                    return _buildMessageBubble(
                      msg: msg,
                      isDark: isDark,
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                      primaryText: primaryText,
                    );
                  },
                ),
              ),

              // Saran Prompt Cepat (Horizontal Scroll - Bebas Kuota Token)
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _quickPrompts.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    const badgeColors = [
                      Color(0xFFFF3B30),
                      Color(0xFF1F8A70),
                      Color(0xFF2196F3),
                      Color(0xFF7856FF),
                    ];
                    final accent = badgeColors[idx % badgeColors.length];

                    return GestureDetector(
                      onTap: () => _sendMessage(_quickPrompts[idx]),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.45),
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _quickPrompts[idx],
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: primaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),

              // Kolom Input Pesan Bawah
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    border: Border(top: BorderSide(color: borderColor)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: isDark
                                ? ThemeManager.darkBg
                                : const Color(0xFFF1F3F5),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: TextField(
                            controller: _inputController,
                            maxLength: _maxInputChars,
                            enabled: _remainingQuota > 0,
                            style: TextStyle(color: primaryText, fontSize: 13.5),
                            textInputAction: TextInputAction.send,
                            onSubmitted: _sendMessage,
                            decoration: InputDecoration(
                              counterText: '',
                              hintText: _remainingQuota > 0
                                  ? 'Tanya kombinasi warna (maks $_maxInputChars huruf)...'
                                  : 'Kuota harian habis, kembali lagi besok!',
                              hintStyle: TextStyle(
                                color: secondaryText,
                                fontSize: 12.5,
                              ),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: _remainingQuota > 0
                            ? () => _sendMessage(_inputController.text)
                            : null,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: _remainingQuota > 0
                                ? const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFFFF3B30),
                                      Color(0xFFFF9500),
                                    ],
                                  )
                                : null,
                            color: _remainingQuota > 0 ? null : Colors.grey,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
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

  /// Kartu Panduan Chropabot: Batas Token, Kemampuan AI & Tips Hemat Kuota
  Widget _buildGuideBanner({
    required bool isDark,
    required Color surfaceColor,
    required Color borderColor,
    required Color primaryText,
    required Color secondaryText,
  }) {
    if (!_showGuideCard) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: GestureDetector(
          onTap: () => setState(() => _showGuideCard = true),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded,
                        size: 16, color: Color(0xFF7856FF)),
                    const SizedBox(width: 8),
                    Text(
                      'Panduan Chropabot & Info Kuota Token',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: primaryText,
                      ),
                    ),
                  ],
                ),
                Icon(Icons.keyboard_arrow_down_rounded,
                    size: 20, color: secondaryText),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF7856FF).withValues(alpha: 0.35),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7856FF).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.auto_awesome_rounded,
                        size: 16, color: Color(0xFF7856FF)),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Panduan & Batasan Token AI',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: primaryText,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => setState(() => _showGuideCard = false),
                child: Icon(Icons.keyboard_arrow_up_rounded,
                    size: 22, color: secondaryText),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFF9500).withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.bolt_rounded,
                    size: 18, color: Color(0xFFFF9500)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Kuota Harian: $_remainingQuota dari $_dailyMessageLimit pesan tersisa hari ini. '
                    'Setiap pertanyaan dibatasi maks. $_maxInputChars huruf dan jawaban AI maks. $_maxOutputTokens token agar tetap cepat & hemat.',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.4,
                      color: primaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _buildGuideSection(
            badgeColor: const Color(0xFF1F8A70),
            title: 'Apa yang bisa Chropabot bantu?',
            items: const [
              'Mencari kombinasi warna & kode HEX yang cocok untuk desain/UI.',
              'Menjelaskan harmoni warna (Analogous, Complement, Triangle, dll.).',
              'Menentukan pembagian proporsi warna 70% - 20% - 10%.',
            ],
            primaryText: primaryText,
            secondaryText: secondaryText,
          ),
          const SizedBox(height: 8),
          _buildGuideSection(
            badgeColor: const Color(0xFF2196F3),
            title: 'Tips agar token lebih hemat:',
            items: const [
              'Gunakan 4 tombol saran cepat di bawah (gratis, tidak memotong kuota).',
              'Tanya langsung ke inti, misal: "Palet 3 warna untuk tema kopi".',
              'Hindari pertanyaan di luar topik warna (otomatis ditolak sistem).',
            ],
            primaryText: primaryText,
            secondaryText: secondaryText,
          ),
        ],
      ),
    );
  }

  Widget _buildGuideSection({
    required Color badgeColor,
    required String title,
    required List<String> items,
    required Color primaryText,
    required Color secondaryText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: badgeColor,
          ),
        ),
        const SizedBox(height: 4),
        ...items.map(
          (line) => Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '• ',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: badgeColor,
                  ),
                ),
                Expanded(
                  child: Text(
                    line,
                    style: TextStyle(
                      fontSize: 11.2,
                      height: 1.35,
                      color: secondaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMessageBubble({
    required ChatMessage msg,
    required bool isDark,
    required Color surfaceColor,
    required Color borderColor,
    required Color primaryText,
  }) {
    final bool isUser = msg.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        decoration: BoxDecoration(
          gradient: isUser
              ? const LinearGradient(
                  colors: [Color(0xFF7856FF), Color(0xFF5E5CE6)],
                )
              : null,
          color: isUser ? null : surfaceColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
          border: isUser ? null : Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          msg.text,
          style: TextStyle(
            color: isUser ? Colors.white : primaryText,
            fontSize: 13.5,
            height: 1.45,
          ),
        ),
      ),
    );
  }

  Widget _buildTypingBubble(
      Color surfaceColor, Color borderColor, Color primaryText) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomRight: Radius.circular(18),
            bottomLeft: Radius.circular(4),
          ),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFFFF3B30),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Chropabot sedang meracik warna...',
              style: TextStyle(
                fontSize: 12.5,
                fontStyle: FontStyle.italic,
                color: primaryText.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }
}