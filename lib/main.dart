import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/api_setup_screen.dart';
import 'screens/app_shell.dart';
import 'theme/dreamland_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: DreamlandColors.paper,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  runApp(const DreamlandApp());
}

class DreamlandApp extends StatefulWidget {
  const DreamlandApp({super.key});

  @override
  State<DreamlandApp> createState() => _DreamlandAppState();
}

class _DreamlandAppState extends State<DreamlandApp> {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  String _baseUrl = '';
  String _locale = 'en';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _restoreSettings();
  }

  Future<void> _restoreSettings() async {
    final url = await _preferences.getString('api_base_url') ?? '';
    final locale = await _preferences.getString('app_locale') ?? 'en';
    if (!mounted) return;
    setState(() {
      _baseUrl = url;
      _locale = {'en', 'mr', 'hi'}.contains(locale) ? locale : 'en';
      _loading = false;
    });
  }

  Future<void> _setBaseUrl(String value) async {
    await _preferences.setString('api_base_url', value);
    if (mounted) setState(() => _baseUrl = value);
  }

  Future<void> _setLocale(String value) async {
    if (!{'en', 'mr', 'hi'}.contains(value)) return;
    await _preferences.setString('app_locale', value);
    if (mounted) setState(() => _locale = value);
  }

  Future<void> _openSettings() async {
    final updated = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => ApiSetupScreen(initialUrl: _baseUrl, locale: _locale)),
    );
    if (updated != null && updated.isNotEmpty) await _setBaseUrl(updated);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Dreamland The Real Properties',
        debugShowCheckedModeBanner: false,
        theme: buildDreamlandTheme(),
        home: _loading
            ? const _SplashScreen()
            : _baseUrl.isEmpty
                ? ApiSetupScreen(locale: _locale, onConnected: _setBaseUrl)
                : AppShell(baseUrl: _baseUrl, locale: _locale, onLocaleChanged: _setLocale, onOpenSettings: _openSettings),
      );
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: DreamlandColors.paper,
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(width: 112, height: 112, child: Image(image: AssetImage('assets/images/dreamland-emblem.webp'), fit: BoxFit.contain)),
            SizedBox(height: 16),
            Text('DREAMLAND', style: TextStyle(color: DreamlandColors.navy, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 4)),
            SizedBox(height: 5),
            Text('THE REAL PROPERTIES', style: TextStyle(color: DreamlandColors.gold, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 2.7)),
            SizedBox(height: 24),
            SizedBox(width: 23, height: 23, child: CircularProgressIndicator(strokeWidth: 2, color: DreamlandColors.gold)),
          ]),
        ),
      );
}
