import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'progress_manager.dart';

/// Server lokal kecil yang menyajikan build WebGL dari assets/unity/
class UnityServer {
  static final InAppLocalhostServer _server =
      InAppLocalhostServer(documentRoot: 'assets/unity', port: 8080);
  static bool _started = false;

  static Future<void> ensureStarted() async {
    if (_started) return;
    await _server.start();
    _started = true;
  }
}

class UnityGamePage extends StatefulWidget {
  final int level;
  const UnityGamePage({super.key, required this.level});

  @override
  State<UnityGamePage> createState() => _UnityGamePageState();
}

class _UnityGamePageState extends State<UnityGamePage> {
  InAppWebViewController? _web;
  bool _serverReady = false;
  bool _loading = true;
  double _progress = 0.08;
  Timer? _progressTimer;
  late int _level;

  // Unity memanggil window.onUnityMessage(json) -> diteruskan ke handler Flutter
  final _bridgeScript = UserScript(
    source: "window.onUnityMessage = function(s){"
        "window.flutter_inappwebview.callHandler('unity', s);};",
    injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
  );

  @override
  void initState() {
    super.initState();
    _level = widget.level;
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _startProgressSimulation();
    UnityServer.ensureStarted().then((_) {
      if (!mounted) return;
      setState(() {
        _serverReady = true;
        if (_progress < 0.25) _progress = 0.25;
      });
    });
  }

  void _startProgressSimulation() {
    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(const Duration(milliseconds: 140), (timer) {
      if (!mounted || !_loading) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_progress < 0.90) {
          _progress = (_progress + 0.025).clamp(0.0, 0.90);
        }
      });
    });
  }

  void _completeLoading() {
    _progressTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _progress = 1.0;
    });
    Future.delayed(const Duration(milliseconds: 220), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  /// unityInstance baru ada setelah Unity selesai dibuat, jadi coba berulang.
  Future<void> _startLevel(int level) async {
    _level = level;
    for (int i = 0; i < 50; i++) {
      final ok = await _web?.evaluateJavascript(
        source: "(function(){if(window.unityInstance){"
            "window.unityInstance.SendMessage('GameManager','StartLevel','$level');"
            "return true;}return false;})()",
      );
      if (ok == true) return;
      await Future.delayed(const Duration(milliseconds: 200));
    }
  }

  Future<void> _onUnityMessage(String raw) async {
    Map<String, dynamic> msg;
    try {
      msg = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }

    switch (msg['type']) {
      case 'unity_ready':
        await _startLevel(_level);
        await Future.delayed(const Duration(milliseconds: 400));
        _completeLoading();
        break;
      case 'level_complete':
        await ProgressManager.saveLevelStars(
            (msg['level'] as num).toInt(), (msg['stars'] as num).toInt());
        break;
      case 'next_level':
        await _startLevel((msg['level'] as num).toInt());
        break;
      case 'back_to_map':
        if (mounted) Navigator.of(context).pop();
        break;
    }
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: Stack(
        children: [
          if (_serverReady)
            InAppWebView(
              initialUrlRequest:
                  URLRequest(url: WebUri('http://localhost:8080/index.html')),
              initialUserScripts: UnmodifiableListView([_bridgeScript]),
              initialSettings: InAppWebViewSettings(
                javaScriptEnabled: true,
                mediaPlaybackRequiresUserGesture: false,
                useHybridComposition: true,
                disableContextMenu: true,
                supportZoom: false,
                useWideViewPort: true,
                loadWithOverviewMode: false,
                builtInZoomControls: false,
                transparentBackground: false,
                cacheEnabled: true,
              ),
              onWebViewCreated: (c) {
                _web = c;
                c.addJavaScriptHandler(
                  handlerName: 'unity',
                  callback: (args) {
                    if (args.isNotEmpty) _onUnityMessage(args[0].toString());
                    return null;
                  },
                );
              },
              onProgressChanged: (c, p) {
                if (!mounted || !_loading) return;
                final mapped = (p / 100.0) * 0.65;
                if (mapped > _progress && mapped <= 0.90) {
                  setState(() => _progress = mapped);
                }
              },
              onConsoleMessage: (c, m) => debugPrint('[Unity] ${m.message}'),
            ),
          // Layar loading menutupi logo/loading bawaan Unity
          if (_loading)
            Positioned.fill(
              child: GameLoadingOverlay(
                progress: _progress,
                mascotAsset: 'assets/logo.png',
                barFillAsset: 'assets/dopamine_bar.png',
              ),
            ),
        ],
      ),
    );
  }
}

class GameLoadingOverlay extends StatefulWidget {
  final double progress;
  final String mascotAsset;
  final String barFillAsset;

  const GameLoadingOverlay({
    super.key,
    required this.progress,
    required this.mascotAsset,
    required this.barFillAsset,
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

    return ColoredBox(
      color: const Color(0xFF1E1E1E),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _animController,
              builder: (context, child) {
                final dy =
                    -6.0 * (0.5 - (_animController.value - 0.5).abs()) * 2.0;
                return Transform.translate(
                  offset: Offset(0, dy),
                  child: child,
                );
              },
              child: Image.asset(
                widget.mascotAsset,
                width: 120,
                height: 120,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 18),
            AnimatedBuilder(
              animation: _animController,
              builder: (context, _) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(letters.length, (i) {
                    final phase =
                        (_animController.value * 2 * math.pi) - (i * 0.45);
                    final s = math.sin(phase);
                    final offsetY = -5.0 * (s > 0 ? s : 0.0);
                    return Transform.translate(
                      offset: Offset(0, offsetY),
                      child: const Text(
                        '',
                      ),
                    );
                  }).asMap().entries.map((entry) {
                    final i = entry.key;
                    final phase =
                        (_animController.value * 2 * math.pi) - (i * 0.45);
                    final s = math.sin(phase);
                    final offsetY = -5.0 * (s > 0 ? s : 0.0);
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
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 18),
            Container(
              width: 250,
              height: 28,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFF121212),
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
      ),
    );
  }
}
