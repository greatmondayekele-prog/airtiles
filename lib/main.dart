import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

const String currentVersion = '1.0.0';
const String versionUrl =
    'https://raw.githubusercontent.com/greatmondayekele-prog/airtiles/main/version.json';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const AirTilesApp());
}

class AirTilesApp extends StatelessWidget {
  const AirTilesApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Air Tiles',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF050508),
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF050508))
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) {
          if (mounted) setState(() => _loading = false);
        },
        onNavigationRequest: (req) {
          // Keep game inside; open external links (WhatsApp/portfolio) outside.
          if (req.url.startsWith('https://wa.me') ||
              req.url.contains('netlify.app')) {
            launchUrl(Uri.parse(req.url),
                mode: LaunchMode.externalApplication);
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ));
    final platform = _controller.platform;
    if (platform is AndroidWebViewController) {
      platform.setMediaPlaybackRequiresUserGesture(false);
      // Grant camera (getUserMedia) requests from the game.
      platform.setOnPlatformPermissionRequest((request) async {
        final status = await Permission.camera.request();
        if (status.isGranted) {
          await request.grant();
        } else {
          await request.deny();
        }
      });
    }
    _loadGame();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkUpdate());
  }

  Future<void> _loadGame() async {
    final html = await rootBundle.loadString('assets/game.html');
    // https baseUrl = secure context, so camera works; game is bundled (offline),
    // only MediaPipe hand-tracking loads from CDN.
    await _controller.loadHtmlString(html,
        baseUrl: 'https://greatmondayekele-prog.github.io/airtiles/');
  }

  bool _isNewer(String latest, String current) {
    final a = latest.split('.').map(int.tryParse).toList();
    final b = current.split('.').map(int.tryParse).toList();
    for (var i = 0; i < 3; i++) {
      final x = i < a.length ? (a[i] ?? 0) : 0;
      final y = i < b.length ? (b[i] ?? 0) : 0;
      if (x != y) return x > y;
    }
    return false;
  }

  Future<void> _checkUpdate() async {
    try {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 8);
      final req = await client.getUrl(Uri.parse(versionUrl));
      final res = await req.close();
      if (res.statusCode != 200) return;
      final body = await res.transform(utf8.decoder).join();
      final data = jsonDecode(body) as Map<String, dynamic>;
      final latest = (data['latest_version'] ?? '').toString();
      final url = (data['download_url'] ?? '').toString();
      final notes = (data['notes'] ?? '').toString();
      if (!mounted || latest.isEmpty || url.isEmpty) return;
      if (_isNewer(latest, currentVersion)) {
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF12121A),
            title: const Text('Update available 🎵',
                style: TextStyle(color: Color(0xFFF5C451))),
            content: Text(
                'Air Tiles v$latest is ready.${notes.isEmpty ? '' : '\n\n$notes'}',
                style: const TextStyle(color: Colors.white70)),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Later')),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFF5C451),
                    foregroundColor: Colors.black),
                onPressed: () {
                  Navigator.pop(ctx);
                  launchUrl(Uri.parse(url),
                      mode: LaunchMode.externalApplication);
                },
                child: const Text('Download update'),
              ),
            ],
          ),
        );
      }
    } catch (_) {
      // Offline / no update — game still plays.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_loading)
              const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Color(0xFFF5C451)),
                    SizedBox(height: 16),
                    Text('AIR TILES',
                        style: TextStyle(
                            color: Color(0xFFF5C451),
                            letterSpacing: 4,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
