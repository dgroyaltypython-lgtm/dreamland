import 'package:material_ui/material_ui.dart';

import '../api/dreamland_api.dart';
import '../app_strings.dart';
import '../theme/dreamland_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/glass_panel.dart';

class ApiSetupScreen extends StatefulWidget {
  const ApiSetupScreen({super.key, this.initialUrl = '', this.locale = 'en', this.onConnected});
  final String initialUrl;
  final String locale;
  final ValueChanged<String>? onConnected;

  @override
  State<ApiSetupScreen> createState() => _ApiSetupScreenState();
}

class _ApiSetupScreenState extends State<ApiSetupScreen> {
  late final TextEditingController _url;
  bool _checking = false;
  String? _error;

  String t(String key) => AppStrings.get(widget.locale, key);

  @override
  void initState() {
    super.initState();
    _url = TextEditingController(text: widget.initialUrl);
  }

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    var value = _url.text.trim();
    value = value.replaceAll(RegExp(r'/+$'), '');
    if (!value.startsWith('https://')) {
      setState(() => _error = 'Enter your secure website address beginning with https://');
      return;
    }
    final parsed = Uri.tryParse(value);
    if (parsed == null || parsed.host.isEmpty || parsed.path.isNotEmpty) {
      setState(() => _error = 'Enter only your website root, without /admin or another page path.');
      return;
    }
    setState(() { _checking = true; _error = null; });
    try {
      await DreamlandApi(value).testConnection();
      if (!mounted) return;
      if (widget.onConnected != null) {
        widget.onConnected!(value);
      } else {
        Navigator.of(context).pop(value);
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: DreamlandColors.paper,
        body: Stack(
          children: [
            Positioned(right: -110, top: -70, child: Container(width: 300, height: 300, decoration: BoxDecoration(shape: BoxShape.circle, color: DreamlandColors.cyan.withValues(alpha: 0.12)))),
            Positioned(left: -120, bottom: -140, child: Container(width: 340, height: 340, decoration: BoxDecoration(shape: BoxShape.circle, color: DreamlandColors.gold.withValues(alpha: 0.14)))),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(22),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 470),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      const Center(child: BrandMark()),
                      const SizedBox(height: 40),
                      Container(
                        padding: const EdgeInsets.all(23),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [DreamlandColors.navy, DreamlandColors.navySoft, DreamlandColors.blue]),
                          boxShadow: [BoxShadow(color: DreamlandColors.navy.withValues(alpha: 0.18), blurRadius: 35, offset: const Offset(0, 17))],
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Container(width: 48, height: 48, decoration: BoxDecoration(color: DreamlandColors.goldLight.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(15), border: Border.all(color: DreamlandColors.gold.withValues(alpha: 0.35))), child: const Icon(Icons.hub_rounded, color: DreamlandColors.goldLight)),
                          const SizedBox(height: 20),
                          Text(t('connect_title'), style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -0.7)),
                          const SizedBox(height: 8),
                          Text(t('connect_subtitle'), style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.55)),
                          const SizedBox(height: 22),
                          Text(t('website_url'), style: const TextStyle(color: DreamlandColors.cream, fontWeight: FontWeight.w800, fontSize: 11)),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _url,
                            keyboardType: TextInputType.url,
                            autocorrect: false,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _connect(),
                            style: const TextStyle(color: DreamlandColors.navy, fontSize: 13, fontWeight: FontWeight.w700),
                            decoration: InputDecoration(
                              hintText: t('example_url'),
                              prefixIcon: const Icon(Icons.link_rounded, color: DreamlandColors.gold),
                              fillColor: Colors.white,
                              filled: true,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                            ),
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 11),
                            Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: DreamlandColors.coral.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(12)), child: Text(_error!, style: const TextStyle(color: Color(0xFFFFDCDC), fontSize: 11, height: 1.45))),
                          ],
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _checking ? null : _connect,
                              style: FilledButton.styleFrom(backgroundColor: DreamlandColors.goldLight, foregroundColor: DreamlandColors.navy, disabledBackgroundColor: DreamlandColors.gold.withValues(alpha: 0.5), padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                              child: _checking ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: DreamlandColors.navy)) : Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.lock_open_rounded, size: 17), const SizedBox(width: 8), Text(t('connect'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13))]),
                            ),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 19),
                      GlassPanel(
                        child: Row(children: [const Icon(Icons.info_outline_rounded, color: DreamlandColors.gold), const SizedBox(width: 10), Expanded(child: Text('Use the root URL of your live PythonAnywhere site. Do not add /admin or /api/v1/properties/.', style: const TextStyle(color: DreamlandColors.muted, fontSize: 11, height: 1.5)))]),
                      ),
                      const SizedBox(height: 18),
                      Center(child: Text('DREAM  •  INVEST  •  OWN', style: TextStyle(color: DreamlandColors.gold.withValues(alpha: 0.95), fontWeight: FontWeight.w900, letterSpacing: 3, fontSize: 10))),
                    ]),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}
