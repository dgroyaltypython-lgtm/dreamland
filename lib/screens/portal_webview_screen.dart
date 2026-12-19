import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../app_strings.dart';
import '../theme/dreamland_theme.dart';

class PortalWebViewScreen extends StatefulWidget {
  const PortalWebViewScreen({
    super.key,
    required this.baseUrl,
    required this.route,
    required this.locale,
    required this.title,
  });

  final String baseUrl;
  final String route;
  final String locale;
  final String title;

  @override
  State<PortalWebViewScreen> createState() => _PortalWebViewScreenState();
}

class _PortalWebViewScreenState extends State<PortalWebViewScreen> {
  late final WebViewController _controller;
  int _progress = 0;
  bool _failed = false;
  bool _languageApplied = false;

  @override
  void initState() {
    super.initState();
    final root = widget.baseUrl.replaceAll(RegExp(r'/+$'), '');
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(DreamlandColors.paper)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (value) {
            if (mounted) setState(() => _progress = value);
          },
          onPageFinished: (url) {
            if (!_languageApplied) {
              _languageApplied = true;
              _applyLanguageAndNavigate();
            }
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true && mounted) setState(() => _failed = true);
          },
        ),
      )
      ..loadRequest(Uri.parse('$root/'));
  }

  Future<void> _applyLanguageAndNavigate() async {
    final language = jsonEncode(widget.locale);
    final route = jsonEncode(widget.route.startsWith('/') ? widget.route : '/${widget.route}');
    final script = '''
      (async function() {
        try {
          const match = document.cookie.match(/(?:^|; )csrftoken=([^;]+)/);
          const csrf = match ? decodeURIComponent(match[1]) : '';
          const nextPath = $route;
          const body = new URLSearchParams();
          body.set('language', $language);
          body.set('next', nextPath);
          await fetch('/language/', {
            method: 'POST',
            credentials: 'same-origin',
            headers: {
              'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8',
              'X-CSRFToken': csrf
            },
            body: body.toString()
          });
          window.location.replace(nextPath);
        } catch (e) {
          window.location.replace($route);
        }
      })();
    ''';
    try {
      await _controller.runJavaScript(script);
    } catch (_) {
      await _controller.loadRequest(Uri.parse('${widget.baseUrl}${widget.route}'));
    }
  }

  Future<bool> _handleBack() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (!didPop && await _handleBack() && context.mounted) Navigator.of(context).pop();
        },
        child: Scaffold(
          backgroundColor: DreamlandColors.paper,
          appBar: AppBar(
            title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () async {
                if (await _handleBack() && context.mounted) Navigator.of(context).pop();
              },
            ),
            actions: [
              IconButton(
                tooltip: 'Reload',
                onPressed: () {
                  setState(() {
                    _failed = false;
                    _languageApplied = true;
                  });
                  _controller.loadRequest(Uri.parse('${widget.baseUrl}${widget.route}'));
                },
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          body: _failed
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off_rounded, size: 42, color: DreamlandColors.coral),
                        const SizedBox(height: 12),
                        Text(AppStrings.get(widget.locale, 'connection_error'), textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () {
                            setState(() => _failed = false);
                            _controller.loadRequest(Uri.parse('${widget.baseUrl}${widget.route}'));
                          },
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text(AppStrings.get(widget.locale, 'retry')),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    if (_progress < 100)
                      LinearProgressIndicator(
                        value: _progress / 100,
                        minHeight: 2,
                        backgroundColor: DreamlandColors.gold.withValues(alpha: 0.15),
                        color: DreamlandColors.gold,
                      ),
                    Expanded(child: WebViewWidget(controller: _controller)),
                  ],
                ),
        ),
      );
}
